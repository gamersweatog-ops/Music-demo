import SwiftUI

@main
struct ScreenTimeMusicDemoApp: App {
    var body: some Scene {
        WindowGroup {
            TimeLimitView()
                .preferredColorScheme(.light)
        }
    }
}

// MARK: - Screen 1: Time Limit
struct TimeLimitView: View {
    @State private var showPasscode = false
    @State private var showOptions = false

    var body: some View {
        if showPasscode {
            PasscodeView()
        } else {
            ZStack {
                Color(UIColor.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Spacer()
                    Spacer()

                    // Hourglass in rounded square — like real iOS Screen Time
                    ZStack {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.55, green: 0.55, blue: 0.58),
                                        Color(red: 0.42, green: 0.42, blue: 0.45)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 72, height: 72)
                        Image(systemName: "hourglass")
                            .font(.system(size: 36, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    .padding(.bottom, 14)

                    Text("Time Limit")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(Color(UIColor.label))
                        .padding(.bottom, 6)

                    Text("You've reached your limit on\nSpotify.")
                        .font(.system(size: 15))
                        .foregroundStyle(Color(UIColor.secondaryLabel))
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)

                    Spacer()
                    Spacer()
                    Spacer()

                    // OK button — iOS style
                    Button {
                        // Does nothing
                    } label: {
                        Text("OK")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(red: 0.0, green: 0.48, blue: 1.0))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 48)
                    .padding(.bottom, 12)

                    // Ask For More Time
                    Button {
                        showOptions = true
                    } label: {
                        Text("Ask For More Time")
                            .font(.system(size: 15))
                            .foregroundStyle(Color(red: 0.0, green: 0.48, blue: 1.0))
                    }
                    .padding(.bottom, 54)
                }
            }
            .preferredColorScheme(.light)
            .confirmationDialog("", isPresented: $showOptions, titleVisibility: .hidden) {
                Button("Send Request") {
                    // does nothing
                }
                Button("Enter Screen Time Passcode") {
                    showPasscode = true
                }
            }
        }
    }
}

// MARK: - Screen 2: Passcode Entry
struct PasscodeView: View {
    @State private var enteredCode = ""
    @State private var unlocked = false
    @State private var shake = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if unlocked {
            SpotifyHomeView(passcode: enteredCode)
                .transition(.opacity)
        } else {
            ZStack {
                Color(UIColor.systemBackground).ignoresSafeArea()

                VStack(spacing: 0) {
                    // Top bar
                    HStack {
                        Text("Enter Passcode")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity)

                        Button {
                            // X button — go back or just do nothing
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Color(UIColor.secondaryLabel))
                                .frame(width: 30, height: 30)
                                .background(Color(UIColor.systemGray5))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    Spacer()

                    // "Enter Screen Time Passcode"
                    Text("Enter Screen Time Passcode")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.primary)
                        .padding(.bottom, 28)

                    // 4 dots
                    HStack(spacing: 20) {
                        ForEach(0..<4, id: \.self) { index in
                            Circle()
                                .stroke(Color(UIColor.darkGray), lineWidth: 1.5)
                                .background(
                                    Circle()
                                        .fill(index < enteredCode.count ? Color(UIColor.darkGray) : Color.clear)
                                )
                                .frame(width: 16, height: 16)
                        }
                    }
                    .modifier(ShakeEffect(shakes: shake ? 4 : 0))
                    .padding(.bottom, 40)

                    Spacer()

                    // Number pad
                    VStack(spacing: 16) {
                        numRow(["1", "2", "3"])
                        numRow(["4", "5", "6"])
                        numRow(["7", "8", "9"])
                        HStack(spacing: 24) {
                            // Empty spacer on left
                            Color.clear
                                .frame(width: 80, height: 80)

                            numKey("0")

                            // Backspace
                            Button {
                                if !enteredCode.isEmpty {
                                    enteredCode.removeLast()
                                }
                            } label: {
                                Image(systemName: "delete.backward")
                                    .font(.system(size: 22))
                                    .foregroundStyle(.primary)
                                    .frame(width: 80, height: 80)
                            }
                        }
                    }
                    .padding(.bottom, 30)
                }
            }
        }
    }

    private func numRow(_ nums: [String]) -> some View {
        HStack(spacing: 24) {
            ForEach(nums, id: \.self) { num in
                numKey(num)
            }
        }
    }

    private func numKey(_ num: String) -> some View {
        Button {
            guard enteredCode.count < 4 else { return }
            enteredCode.append(num)

            if enteredCode.count == 4 {
                // Any code works — unlock after brief delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        unlocked = true
                    }
                }
            }
        } label: {
            VStack(spacing: 1) {
                Text(num)
                    .font(.system(size: 34, weight: .regular))
                    .foregroundStyle(.primary)
                if !subtitleForNum(num).isEmpty {
                    Text(subtitleForNum(num))
                        .font(.system(size: 10, weight: .medium))
                        .tracking(1.5)
                        .foregroundStyle(Color(UIColor.secondaryLabel))
                }
            }
            .frame(width: 78, height: 78)
            .background(Color(UIColor.tertiarySystemFill))
            .clipShape(Circle())
        }
    }

    private func subtitleForNum(_ num: String) -> String {
        switch num {
        case "1": return ""
        case "2": return "A B C"
        case "3": return "D E F"
        case "4": return "G H I"
        case "5": return "J K L"
        case "6": return "M N O"
        case "7": return "P Q R S"
        case "8": return "T U V"
        case "9": return "W X Y Z"
        case "0": return ""
        default: return ""
        }
    }
}

// Shake animation modifier
struct ShakeEffect: GeometryEffect {
    var shakes: CGFloat
    var animatableData: CGFloat {
        get { shakes }
        set { shakes = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 10 * sin(shakes * .pi * 2), y: 0))
    }
}

// MARK: - Color Palette (Spotify)
private let spGreen = Color(red: 0.114, green: 0.725, blue: 0.329)
private let spBlack = Color(red: 0.071, green: 0.071, blue: 0.071)
private let spDarkBg = Color(red: 0.075, green: 0.075, blue: 0.075)
private let spCard = Color(red: 0.165, green: 0.165, blue: 0.165)
private let spGray = Color(red: 0.698, green: 0.698, blue: 0.698)
private let spDarkGray = Color(red: 0.40, green: 0.40, blue: 0.40)
private let spPlayerBar = Color(red: 0.14, green: 0.37, blue: 0.22)

// MARK: - Track Data
struct TrackInfo: Identifiable {
    let id = UUID()
    let title: String
    let artist: String
    let colors: [Color]
    let icon: String
    let duration: String
}

private let allTracks: [TrackInfo] = [
    TrackInfo(title: "Blinding Lights", artist: "The Weeknd", colors: [.red, .orange], icon: "headphones", duration: "3:20"),
    TrackInfo(title: "Levitating", artist: "Dua Lipa", colors: [.purple, .pink], icon: "music.mic", duration: "3:23"),
    TrackInfo(title: "Heat Waves", artist: "Glass Animals", colors: [.orange, .yellow], icon: "flame.fill", duration: "3:58"),
    TrackInfo(title: "Stay", artist: "The Kid LAROI, Justin Bieber", colors: [.blue, .cyan], icon: "waveform", duration: "2:21"),
    TrackInfo(title: "good 4 u", artist: "Olivia Rodrigo", colors: [.red, .purple], icon: "heart.fill", duration: "2:58"),
    TrackInfo(title: "Peaches", artist: "Justin Bieber ft. Daniel Caesar", colors: [.pink, .orange], icon: "leaf.fill", duration: "3:18"),
    TrackInfo(title: "Montero", artist: "Lil Nas X", colors: [.red, .black], icon: "flame.fill", duration: "2:17"),
    TrackInfo(title: "Kiss Me More", artist: "Doja Cat ft. SZA", colors: [.purple, .blue], icon: "sparkles", duration: "3:28"),
]

// Quick access items for home grid
private struct QuickItem: Identifiable {
    let id = UUID()
    let title: String
    let colors: [Color]
    let icon: String
}

private let quickItems: [QuickItem] = [
    QuickItem(title: "Liked Songs", colors: [Color(red: 0.30, green: 0.25, blue: 0.75), Color(red: 0.45, green: 0.35, blue: 0.85)], icon: "heart.fill"),
    QuickItem(title: "Daily Mix 1", colors: [Color(red: 0.55, green: 0.22, blue: 0.62), Color(red: 0.65, green: 0.32, blue: 0.72)], icon: "waveform"),
    QuickItem(title: "Discover Weekly", colors: [Color(red: 0.12, green: 0.52, blue: 0.35), Color(red: 0.22, green: 0.62, blue: 0.45)], icon: "sparkle.magnifyingglass"),
    QuickItem(title: "Chill Hits", colors: [Color(red: 0.18, green: 0.42, blue: 0.72), Color(red: 0.28, green: 0.52, blue: 0.82)], icon: "leaf.fill"),
    QuickItem(title: "Release Radar", colors: [Color(red: 0.35, green: 0.65, blue: 0.35), Color(red: 0.45, green: 0.75, blue: 0.45)], icon: "antenna.radiowaves.left.and.right"),
    QuickItem(title: "Top Hits 2024", colors: [Color(red: 0.85, green: 0.35, blue: 0.15), Color(red: 0.95, green: 0.45, blue: 0.25)], icon: "chart.line.uptrend.xyaxis"),
]

// Album section items
private struct AlbumItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let type: String
    let colors: [Color]
    let icon: String
}

private let albumItems: [AlbumItem] = [
    AlbumItem(title: "100 Greatest Christmas Songs", subtitle: "Various Artists", type: "Compilation", colors: [.red, Color(red: 0.60, green: 0.15, blue: 0.15)], icon: "snowflake"),
    AlbumItem(title: "Merry Christmas", subtitle: "Mariah Carey", type: "Album", colors: [.red, .white], icon: "gift.fill"),
    AlbumItem(title: "The Life of the Party", subtitle: "Taylor Swift", type: "Album", colors: [Color(red: 0.15, green: 0.55, blue: 0.65), Color(red: 0.25, green: 0.65, blue: 0.75)], icon: "music.note"),
    AlbumItem(title: "Midnights", subtitle: "Taylor Swift", type: "Album", colors: [Color(red: 0.15, green: 0.15, blue: 0.35), Color(red: 0.25, green: 0.25, blue: 0.45)], icon: "moon.stars.fill"),
]

private let recommendedItems: [AlbumItem] = [
    AlbumItem(title: "Fama De Louco", subtitle: "Zé Neto & Cristiano", type: "Single", colors: [Color(red: 0.85, green: 0.65, blue: 0.15), Color(red: 0.75, green: 0.55, blue: 0.10)], icon: "music.mic"),
    AlbumItem(title: "O Melhor De Mim", subtitle: "Simone Mendes", type: "EP", colors: [Color(red: 0.80, green: 0.25, blue: 0.35), Color(red: 0.70, green: 0.15, blue: 0.25)], icon: "heart.fill"),
    AlbumItem(title: "Sertanejo Hits", subtitle: "Various Artists", type: "Album", colors: [Color(red: 0.35, green: 0.55, blue: 0.25), Color(red: 0.25, green: 0.45, blue: 0.15)], icon: "guitars.fill"),
]

// MARK: - Album Art View
struct AlbumArt: View {
    let colors: [Color]
    let icon: String
    let size: CGFloat
    var cornerRadius: CGFloat = 4

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: colors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Image(systemName: icon)
                .font(.system(size: size * 0.3, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Screen 3: Spotify Home
struct SpotifyHomeView: View {
    let passcode: String
    @State private var selectedTab = 0
    @State private var isPlaying = true
    @State private var currentTrack = allTracks[0]
    @State private var progress: Double = 0.4
    @State private var showNowPlaying = false
    @State private var showProfile = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                homeContent
                    .tabItem {
                        Image(systemName: "house.fill")
                        Text("Home")
                    }
                    .tag(0)

                searchContent
                    .tabItem {
                        Image(systemName: "magnifyingglass")
                        Text("Search")
                    }
                    .tag(1)

                libraryContent
                    .tabItem {
                        Image(systemName: "books.vertical.fill")
                        Text("Your Library")
                    }
                    .tag(2)

                // Premium tab placeholder
                Color.black
                    .tabItem {
                        Image(systemName: "sparkle")
                        Text("Premium")
                    }
                    .tag(3)

                // Create tab placeholder
                Color.black
                    .tabItem {
                        Image(systemName: "plus.square.fill")
                        Text("Create")
                    }
                    .tag(4)
            }
            .tint(.white)

            // Mini player bar above tabs
            miniPlayerBar
                .padding(.bottom, 49)
                .onTapGesture { showNowPlaying = true }
        }
        .fullScreenCover(isPresented: $showNowPlaying) {
            NowPlayingView(
                track: currentTrack,
                isPlaying: $isPlaying,
                progress: $progress,
                onDismiss: { showNowPlaying = false },
                onNext: { nextTrack() },
                onPrev: { prevTrack() }
            )
        }
        .sheet(isPresented: $showProfile) {
            ProfileSheetView(passcode: passcode)
        }
    }

    // MARK: - Mini Player
    private var miniPlayerBar: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                AlbumArt(colors: currentTrack.colors, icon: currentTrack.icon, size: 40, cornerRadius: 4)

                VStack(alignment: .leading, spacing: 1) {
                    Text(currentTrack.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(currentTrack.artist)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.7))
                        .lineLimit(1)
                }

                Spacer()

                // Speaker icon
                Button {} label: {
                    Image(systemName: "hifispeaker.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.trailing, 4)

                // Play/pause
                Button { isPlaying.toggle() } label: {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            // Green progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 2)
                    Rectangle()
                        .fill(spGreen)
                        .frame(width: geo.size.width * progress, height: 2)
                }
            }
            .frame(height: 2)
        }
        .background(spPlayerBar)
    }

    // MARK: - Home Content
    private var homeContent: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Profile + filter chips
                    HStack(spacing: 10) {
                        // Profile circle
                        Button { showProfile = true } label: {
                            ZStack {
                                Circle()
                                    .fill(Color(red: 0.25, green: 0.55, blue: 0.85))
                                    .frame(width: 34, height: 34)
                                Text(String(passcode.prefix(1)))
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                filterChip("All", selected: true)
                                filterChip("Music", selected: false)
                                filterChip("Podcasts", selected: false)
                                filterChip("Wrapped", selected: false, highlight: true)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 14)

                    // Quick access grid (2 columns, compact rows)
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                        ForEach(quickItems) { item in
                            Button {
                                currentTrack = allTracks.randomElement()!
                                isPlaying = true
                            } label: {
                                HStack(spacing: 0) {
                                    AlbumArt(colors: item.colors, icon: item.icon, size: 48, cornerRadius: 4)
                                    Text(item.title)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(.white)
                                        .lineLimit(2)
                                        .padding(.horizontal, 8)
                                    Spacer(minLength: 0)

                                    // Three-dot menu on first item
                                    if item.title == quickItems.first?.title {
                                        Image(systemName: "ellipsis")
                                            .font(.system(size: 14))
                                            .foregroundStyle(spGray)
                                            .padding(.trailing, 8)
                                    }
                                }
                                .frame(height: 48)
                                .background(spCard)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)

                    // "Albums featuring songs you like" section
                    Text("Albums featuring songs you like")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 14)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(albumItems) { item in
                                VStack(alignment: .leading, spacing: 8) {
                                    AlbumArt(colors: item.colors, icon: item.icon, size: 160, cornerRadius: 6)
                                    Text(item.type)
                                        .font(.system(size: 12))
                                        .foregroundStyle(spGray)
                                    Text(item.title)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(.white)
                                        .lineLimit(2)
                                    Text(item.subtitle)
                                        .font(.system(size: 12))
                                        .foregroundStyle(spGray)
                                        .lineLimit(1)
                                }
                                .frame(width: 160)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 28)

                    // "Recommended for today" section
                    Text("Recommended for today")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 14)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(recommendedItems) { item in
                                VStack(alignment: .leading, spacing: 8) {
                                    AlbumArt(colors: item.colors, icon: item.icon, size: 160, cornerRadius: 6)
                                    Text(item.type)
                                        .font(.system(size: 12))
                                        .foregroundStyle(spGray)
                                    Text(item.title)
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(.white)
                                        .lineLimit(2)
                                    Text(item.subtitle)
                                        .font(.system(size: 12))
                                        .foregroundStyle(spGray)
                                        .lineLimit(1)
                                }
                                .frame(width: 160)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 28)

                    // "Made For You"
                    Text("Made For You")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 14)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            madeForYouCard("Daily Mix 1", "The Night Owls, Coastline and more", [Color(red: 0.55, green: 0.22, blue: 0.62), Color(red: 0.65, green: 0.32, blue: 0.72)], "waveform")
                            madeForYouCard("Daily Mix 2", "Electric Dreams, Metro Sound", [Color(red: 0.18, green: 0.42, blue: 0.72), Color(red: 0.28, green: 0.52, blue: 0.82)], "waveform")
                            madeForYouCard("Discover Weekly", "Your weekly mixtape of fresh music", [spGreen, Color(red: 0.22, green: 0.82, blue: 0.42)], "sparkle.magnifyingglass")
                        }
                        .padding(.horizontal, 16)
                    }

                    Spacer(minLength: 120)
                }
            }
            .background(spDarkBg.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func filterChip(_ title: String, selected: Bool, highlight: Bool = false) -> some View {
        Text(title)
            .font(.system(size: 14, weight: .medium))
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .background(highlight ? Color(red: 0.55, green: 0.75, blue: 0.15) : (selected ? .white : spCard))
            .foregroundStyle(highlight ? .black : (selected ? .black : .white))
            .clipShape(Capsule())
    }

    private func madeForYouCard(_ title: String, _ subtitle: String, _ colors: [Color], _ icon: String) -> some View {
        Button {
            currentTrack = allTracks.randomElement()!
            isPlaying = true
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                AlbumArt(colors: colors, icon: icon, size: 150, cornerRadius: 6)
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(spGray)
                    .lineLimit(2)
                    .frame(height: 28, alignment: .top)
            }
            .frame(width: 150)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Search Content
    private var searchContent: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Search")
                        .font(.system(size: 28, weight: .bold))
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 14)

                    // Search bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(spBlack)
                        Text("What do you want to listen to?")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Color(red: 0.45, green: 0.45, blue: 0.45))
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 13)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 22)

                    Text("Browse all")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        genreTile("Pop", Color(red: 0.80, green: 0.25, blue: 0.55), "music.mic.circle.fill")
                        genreTile("Hip-Hop", Color(red: 0.85, green: 0.50, blue: 0.15), "headphones.circle.fill")
                        genreTile("Rock", Color(red: 0.75, green: 0.18, blue: 0.18), "guitars.fill")
                        genreTile("R&B", Color(red: 0.35, green: 0.20, blue: 0.60), "music.note.list")
                        genreTile("Podcasts", Color(red: 0.12, green: 0.52, blue: 0.35), "mic.fill")
                        genreTile("Indie", Color(red: 0.45, green: 0.55, blue: 0.65), "music.quarternote.3")
                        genreTile("Chill", Color(red: 0.18, green: 0.55, blue: 0.68), "leaf.fill")
                        genreTile("Workout", Color(red: 0.85, green: 0.35, blue: 0.15), "figure.run")
                    }
                    .padding(.horizontal, 16)

                    Spacer(minLength: 120)
                }
            }
            .background(spDarkBg.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func genreTile(_ title: String, _ color: Color, _ icon: String) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 8)
                .fill(color)
            VStack(alignment: .leading) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(12)
            Image(systemName: icon)
                .font(.system(size: 42))
                .foregroundStyle(.white.opacity(0.2))
                .rotationEffect(.degrees(25))
                .offset(x: 90, y: 50)
        }
        .frame(height: 100)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Library Content
    private var libraryContent: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Top bar
                    HStack {
                        Button { showProfile = true } label: {
                            ZStack {
                                Circle()
                                    .fill(Color(red: 0.25, green: 0.55, blue: 0.85))
                                    .frame(width: 32, height: 32)
                                Text(String(passcode.prefix(1)))
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(.white)
                            }
                        }
                        Text("Your Library")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.white)
                        Spacer()
                        Button {} label: {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 20))
                                .foregroundStyle(.white)
                        }
                        .padding(.trailing, 6)
                        Button {} label: {
                            Image(systemName: "plus")
                                .font(.system(size: 24))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 10)

                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterChip("Playlists", selected: true)
                            filterChip("Artists", selected: false)
                            filterChip("Albums", selected: false)
                            filterChip("Podcasts & Shows", selected: false)
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 10)

                    // Sort
                    HStack {
                        Button {} label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.up.arrow.down")
                                    .font(.system(size: 12))
                                Text("Recents")
                                    .font(.system(size: 13, weight: .medium))
                            }
                            .foregroundStyle(.white)
                        }
                        Spacer()
                        Button {} label: {
                            Image(systemName: "square.grid.2x2")
                                .font(.system(size: 18))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)

                    // Playlist rows
                    libRow("Liked Songs", "Playlist · 248 songs", [Color(red: 0.30, green: 0.25, blue: 0.75), Color(red: 0.45, green: 0.35, blue: 0.85)], "heart.fill", pinned: true)
                    libRow("Daily Mix 1", "Playlist · The Weeknd, Dua Lipa", [Color(red: 0.55, green: 0.22, blue: 0.62), Color(red: 0.65, green: 0.32, blue: 0.72)], "waveform")
                    libRow("Chill Vibes", "Playlist · Glass Animals, Soft Focus", [Color(red: 0.22, green: 0.58, blue: 0.52), Color(red: 0.32, green: 0.68, blue: 0.62)], "leaf.fill")
                    libRow("Road Trip", "Playlist · Justin Bieber, Doja Cat", [Color(red: 0.85, green: 0.45, blue: 0.15), Color(red: 0.95, green: 0.55, blue: 0.25)], "car.fill")
                    libRow("Focus Flow", "Playlist · Lo-fi, Ambient", [Color(red: 0.18, green: 0.42, blue: 0.72), Color(red: 0.28, green: 0.52, blue: 0.82)], "brain.head.profile.fill")
                    libRow("Workout Energy", "Playlist · Lil Nas X, City Pulse", [Color(red: 0.85, green: 0.35, blue: 0.15), Color(red: 0.95, green: 0.45, blue: 0.25)], "figure.run")
                    libRow("Late Night", "Playlist · The Weeknd, Metro Sound", [Color(red: 0.12, green: 0.12, blue: 0.35), Color(red: 0.22, green: 0.22, blue: 0.45)], "moon.stars.fill")

                    Spacer(minLength: 120)
                }
            }
            .background(spDarkBg.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func libRow(_ title: String, _ subtitle: String, _ colors: [Color], _ icon: String, pinned: Bool = false) -> some View {
        Button {
            currentTrack = allTracks.randomElement()!
            isPlaying = true
        } label: {
            HStack(spacing: 12) {
                AlbumArt(colors: colors, icon: icon, size: 56, cornerRadius: 4)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    HStack(spacing: 4) {
                        if pinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(spGreen)
                        }
                        Text(subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(spGray)
                            .lineLimit(1)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }

    // Track controls
    private func nextTrack() {
        if let idx = allTracks.firstIndex(where: { $0.title == currentTrack.title }) {
            currentTrack = allTracks[(idx + 1) % allTracks.count]
        }
        progress = 0
    }
    private func prevTrack() {
        if let idx = allTracks.firstIndex(where: { $0.title == currentTrack.title }) {
            currentTrack = allTracks[(idx - 1 + allTracks.count) % allTracks.count]
        }
        progress = 0
    }
}

// MARK: - Now Playing
struct NowPlayingView: View {
    let track: TrackInfo
    @Binding var isPlaying: Bool
    @Binding var progress: Double
    let onDismiss: () -> Void
    let onNext: () -> Void
    let onPrev: () -> Void

    @State private var volume: Double = 0.65
    @State private var shuffleOn = false
    @State private var repeatOn = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [track.colors.first ?? .gray, track.colors.first?.opacity(0.3) ?? .gray, .black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button { onDismiss() } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("PLAYING FROM PLAYLIST")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.6))
                        Text("Daily Mix 1")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Button {} label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                Spacer()

                // Album art
                AlbumArt(colors: track.colors, icon: track.icon, size: 320, cornerRadius: 8)
                    .shadow(color: .black.opacity(0.5), radius: 30, y: 20)

                Spacer()

                // Track info + heart
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(track.title)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(.white)
                        Text(track.artist)
                            .font(.system(size: 16))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    Spacer()
                    Button {} label: {
                        Image(systemName: "heart")
                            .font(.system(size: 22))
                            .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 20)

                // Progress
                VStack(spacing: 6) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.3)).frame(height: 4)
                            Capsule().fill(.white).frame(width: geo.size.width * progress, height: 4)
                            Circle().fill(.white).frame(width: 12, height: 12)
                                .offset(x: geo.size.width * progress - 6)
                        }
                        .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                            progress = max(0, min(1, v.location.x / geo.size.width))
                        })
                    }
                    .frame(height: 12)

                    HStack {
                        Text(timeStr(progress * 200))
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.6))
                        Spacer()
                        Text(track.duration)
                            .font(.system(size: 11))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 16)

                // Controls
                HStack(spacing: 32) {
                    Button { shuffleOn.toggle() } label: {
                        Image(systemName: "shuffle")
                            .font(.system(size: 20))
                            .foregroundStyle(shuffleOn ? spGreen : .white.opacity(0.7))
                    }
                    Button { onPrev() } label: {
                        Image(systemName: "backward.end.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.white)
                    }
                    Button { isPlaying.toggle() } label: {
                        ZStack {
                            Circle().fill(.white).frame(width: 64, height: 64)
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(.black)
                        }
                    }
                    Button { onNext() } label: {
                        Image(systemName: "forward.end.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.white)
                    }
                    Button { repeatOn.toggle() } label: {
                        Image(systemName: "repeat")
                            .font(.system(size: 20))
                            .foregroundStyle(repeatOn ? spGreen : .white.opacity(0.7))
                    }
                }
                .padding(.bottom, 20)

                // Volume
                HStack(spacing: 10) {
                    Image(systemName: "speaker.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.6))
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.3)).frame(height: 4)
                            Capsule().fill(.white).frame(width: geo.size.width * volume, height: 4)
                        }
                        .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                            volume = max(0, min(1, v.location.x / geo.size.width))
                        })
                    }
                    .frame(height: 12)
                    Image(systemName: "speaker.wave.3.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.6))
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 16)

                // Bottom icons
                HStack {
                    Button {} label: {
                        Image(systemName: "hifispeaker.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                    Spacer()
                    Button {} label: {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 16))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 24)
            }
        }
    }

    private func timeStr(_ s: Double) -> String {
        let m = Int(s) / 60; let ss = Int(s) % 60
        return String(format: "%d:%02d", m, ss)
    }
}

// MARK: - Profile Sheet
struct ProfileSheetView: View {
    let passcode: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.075, green: 0.075, blue: 0.075).ignoresSafeArea()

                VStack(spacing: 20) {
                    // Large profile circle
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.25, green: 0.55, blue: 0.85))
                            .frame(width: 100, height: 100)
                        Text(String(passcode.prefix(1)))
                            .font(.system(size: 44, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.top, 30)

                    // Name = passcode displayed as username
                    Text(passcode)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)

                    // Spotify handle
                    Text("@\(passcode.lowercased())")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(red: 0.698, green: 0.698, blue: 0.698))
                        .padding(.top, -12)

                    // Spotify-style profile details
                    Text("1 Public Playlist · 3 Followers · 12 Following")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(red: 0.698, green: 0.698, blue: 0.698))

                    // Edit profile button
                    Button {} label: {
                        Text("Edit profile")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .overlay(
                                Capsule()
                                    .stroke(Color.white.opacity(0.4), lineWidth: 1)
                            )
                    }

                    Spacer()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background(Color.white.opacity(0.15))
                            .clipShape(Circle())
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }
}
