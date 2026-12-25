import SwiftUI

struct GameSetupView: View {
    @StateObject private var gameState: GameState
    @State private var showEasterEgg = false
    @State private var highlightErrors = false
    @State private var arrangement = Arrangement()

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    @ScaledMetric(relativeTo: .largeTitle) private var titleFontSize: CGFloat = 40
    @ScaledMetric(relativeTo: .largeTitle) private var compactTitleFontSize: CGFloat = 26

    private let onStart: ([Player]) -> Void

    init(initialPlayers: [Player]? = nil, onStart: @escaping ([Player]) -> Void = { _ in }) {
        _gameState = StateObject(
            wrappedValue: GameState(players: initialPlayers ?? [Player(), Player()])
        )
        self.onStart = onStart
    }

    /// What the setup screen arranges itself by, read from the space it's given.
    private struct Arrangement: Equatable {
        /// True in short windows (iPhone Mirroring pulled short): the title
        /// shrinks and the ready note moves beside Start, so more names show.
        var isShortHeight = false
        /// Set when a fold runs top to bottom through the screen (iPhone Duo open):
        /// the players take the left page, the title and Start the right.
        var pages: Pages?
        /// The page holding the title, where the Easter egg card centres; nil
        /// when the screen isn't divided.
        var titlePage: CGRect?

        init() {}

        init(_ space: AvailableSpace) {
            pages = space.pages
            titlePage = space.pages?.trailing ?? space.upperPage
            isShortHeight = LayoutMode.isShort(height: pages?.trailing.height ?? space.size.height)
        }
    }

    private var isShortHeight: Bool { arrangement.isShortHeight }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            Group {
                if let pages = arrangement.pages {
                    pagedLayout(pages)
                } else {
                    stackedLayout
                }
            }
            .onAvailableSpace(update: $arrangement, Arrangement.init)
        }
        .overlay {
            EasterEggOverlay(isPresented: $showEasterEgg, page: arrangement.titlePage)
        }
        .onChange(of: gameState.players) { _, _ in
            highlightErrors = false
        }
    }

    private var stackedLayout: some View {
        VStack(spacing: 0) {
            headerSection

            ScrollView {
                playerSection
                    .padding(.horizontal, 16)
                    .padding(.top, isShortHeight ? 14 : 28)
                    .padding(.bottom, 12)
                    .frame(maxWidth: Theme.contentMaxWidth)
                    .frame(maxWidth: .infinity)
            }

            pinnedStartSection
        }
    }

    /// Open like a book: the roster gets the whole left page; the title and
    /// Start Game share the right page. Nothing sits in the fold between them.
    private func pagedLayout(_ pages: Pages) -> some View {
        HStack(spacing: pages.spacing) {
            ScrollView {
                playerSection
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    .padding(.bottom, 12)
                    .frame(maxWidth: Theme.contentMaxWidth)
                    .frame(maxWidth: .infinity)
            }
            .page(pages.leading)

            VStack(spacing: 0) {
                headerSection
                Spacer(minLength: 0)
                pinnedStartSection
            }
            .page(pages.trailing)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 7) {
            Text("Skyjo Scorekeeper")
                .font(.system(
                    size: isShortHeight ? compactTitleFontSize : titleFontSize,
                    weight: .heavy,
                    design: .rounded
                ))
                .foregroundStyle(colorSchemeContrast == .increased ? Theme.brandTintHighContrast : Theme.brandTint)
                .tracking(isShortHeight ? -0.8 : -1.5)
                .onLongPressGesture(minimumDuration: 3) {
                    showEasterEgg = true
                }

            if !isShortHeight {
                Text("Who's playing today?")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, isShortHeight ? 12 : 20)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Player list

    private var playerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("PLAYERS")
                .font(.system(.footnote, design: .rounded, weight: .medium))
                .foregroundStyle(.secondary)
                .tracking(0.6)
                .padding(.horizontal, 6)
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 0) {
                ForEach(gameState.players) { player in
                    let index = playerIndex(for: player.id)
                    PlayerRowView(
                        name: nameBinding(for: player.id),
                        placeholder: String(localized: "Player \(index + 1)"),
                        avatarLabel: avatarLabel(for: player),
                        colorIndex: index,
                        isFilled: player.isValid,
                        showError: highlightErrors && !player.isValid,
                        canRemove: gameState.canRemovePlayer,
                        onRemove: { gameState.remove(player) }
                    )
                    if player.id != gameState.players.last?.id {
                        Divider().padding(.leading, 56)
                    }
                }
            }
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.06), radius: 3, y: 1)

            if gameState.canAddPlayer {
                addPlayerButton
            }
        }
    }

    private var addPlayerButton: some View {
        Button {
            gameState.addPlayer()
        } label: {
            HStack(spacing: 12) {
                Circle()
                    .fill(Color(.systemGreen))
                    .frame(width: 30, height: 30)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                    }
                Text("Add Player")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(.primary)
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 54)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: .black.opacity(0.06), radius: 3, y: 1)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Start section

    private var pinnedStartSection: some View {
        startSection
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            .frame(maxWidth: Theme.contentMaxWidth)
            .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var startSection: some View {
        if isShortHeight {
            HStack(spacing: 14) {
                startButton
                statusText
                    .lineLimit(1)
            }
        } else {
            VStack(spacing: 11) {
                startButton
                statusText
            }
        }
    }

    private var startButton: some View {
        Button(action: attemptStart) {
            Label("Start Game", systemImage: "play.fill")
                .font(.system(.headline, design: .rounded))
                .frame(maxWidth: .infinity)
                .frame(minHeight: isShortHeight ? 52 : 58)
        }
        .buttonStyle(PrimaryButtonStyle(isEnabled: gameState.canStart))
        .disabled(!gameState.canStart)
    }

    private var statusText: some View {
        Text(statusNote)
            .font(.system(.footnote, design: .rounded))
            .foregroundStyle(statusColor)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.15), value: gameState.canStart)
    }

    private var statusColor: Color {
        let highContrast = colorSchemeContrast == .increased
        if gameState.canStart {
            return highContrast ? Theme.positiveTextHighContrast : Theme.positiveText
        }
        return highContrast ? Theme.hintTextHighContrast : Theme.hintText
    }

    private var statusNote: String {
        if gameState.canStart {
            let count = gameState.players.count
            return String(localized: "\(count) players ready")
        }
        return String(localized: "Enter at least 2 names to start")
    }

    private func attemptStart() {
        let hasBlankAmongFilled = gameState.players.contains { !$0.isValid }
            && !gameState.validPlayers.isEmpty

        if hasBlankAmongFilled {
            highlightErrors = true
            return
        }

        if let players = gameState.committedPlayers() {
            onStart(players)
        }
    }

    // MARK: - Helpers

    private func nameBinding(for id: UUID) -> Binding<String> {
        Binding(
            get: { gameState.players.first(where: { $0.id == id })?.name ?? "" },
            set: { newValue in
                guard let index = gameState.players.firstIndex(where: { $0.id == id }) else { return }
                gameState.players[index].name = newValue
            }
        )
    }

    private func playerIndex(for id: UUID) -> Int {
        gameState.players.firstIndex(where: { $0.id == id }) ?? 0
    }

    private func avatarLabel(for player: Player) -> String {
        guard !player.trimmedName.isEmpty else {
            return "\(playerIndex(for: player.id) + 1)"
        }
        return String(player.trimmedName.prefix(1)).uppercased()
    }
}

// MARK: - Button style

struct PrimaryButtonStyle: ButtonStyle {
    let isEnabled: Bool

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let highContrast = colorSchemeContrast == .increased
        let isDark = colorScheme == .dark
        let brand = highContrast ? Theme.brandHighContrast : Theme.brand
        // On dark, a 28% fill all but vanishes: switched off reads as a dimmed
        // label on a half-strength fill instead.
        let disabledFill = isDark ? 0.5 : 0.28
        let disabledLabel = isDark ? 0.5 : 1.0
        return configuration.label
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(brand.opacity(isEnabled ? 1.0 : disabledFill))
            )
            .overlay {
                if isDark && highContrast {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Theme.brandTintHighContrast.opacity(isEnabled ? 1.0 : 0.5), lineWidth: 1.5)
                }
            }
            .foregroundStyle(.white.opacity(isEnabled ? 1.0 : disabledLabel))
            .scaleEffect(configuration.isPressed && isEnabled ? 0.985 : 1.0)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
