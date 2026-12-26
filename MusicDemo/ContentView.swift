import SwiftUI

@main
struct ScreenTimeMusicDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoGateView()
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Gate View
struct DemoGateView: View {
    @AppStorage("demoProfileName") private var profileName = ""
    @State private var enteredNumber = ""
    @State private var showError = false
    @State private var unlocked = false

    private let green = Color(red: 0.12, green: 0.78, blue: 0.38)

    var body: some View {
        Group {
            if unlocked {
                MusicHomeView(profileName: profileName)
            } else {
                gateContent
            }
        }
    }

    private var gateContent: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 22) {
                Spacer()
                Image(systemName: "music.note")
                    .font(.system(size: 42, weight: .bold))
                    .foregroundStyle(green)
                Text("Music Demo")
                    .font(.largeTitle.bold())
                Text("CLASSROOM SIMULATION")
                    .font(.caption.weight(.heavy))
                    .tracking(2)
                    .foregroundStyle(green)
                Text("Enter any 4–6 digit demo number to continue. This is not Apple's Screen Time and does not check or collect a real passcode.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)

                Text(enteredNumber.isEmpty ? "— — — —" : enteredNumber.map { _ in "●" }.joined(separator: " "))
                    .font(.title2.monospaced())
                    .tracking(5)
                    .padding(.vertical, 12)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 14) {
                    ForEach(1...9, id: \.self) { number in
                        numberButton("\(number)")
                    }
                    numberButton("⌫") { if !enteredNumber.isEmpty { enteredNumber.removeLast() } }
                    numberButton("0")
                    numberButton("✓") { continueToDemo() }
                }
                .padding(.horizontal, 34)

                if showError {
                    Text("Enter 4–6 digits to open the demo.")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                }
                Spacer()
                Text("No real Screen Time data is accessed.")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.45))
                    .padding(.bottom, 10)
            }
            .padding()
        }
    }

    private func numberButton(_ title: String, action: (() -> Void)? = nil) -> some View {
        Button {
            if let action {
                action()
            } else if enteredNumber.count < 6 {
                enteredNumber.append(title)
            }
        } label: {
            Text(title)
                .font(.title2.weight(.semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(Color.white.opacity(0.09))
                .clipShape(Circle())
                .foregroundStyle(title == "✓" ? green : .white)
        }
        .buttonStyle(.plain)
    }

    private func continueToDemo() {
        guard (4...6).contains(enteredNumber.count) else {
            showError = true
            return
        }
        profileName = enteredNumber
        unlocked = true
    }
}

// MARK: - Color Helpers
private let spotifyGreen = Color(red: 0.114, green: 0.725, blue: 0.329)
private let spotifyBlack = Color(red: 0.071, green: 0.071, blue: 0.071)
private let spotifyDarkGray = Color(red: 0.11, green: 0.11, blue: 0.11)
private let spotifyCardGray = Color(red: 0.165, green: 0.165, blue: 0.165)
private let spotifyLightGray = Color(red: 0.698, green: 0.698, blue: 0.698)
private let spotifyPlayerBg = Color(red: 0.15, green: 0.15, blue: 0.15)

// MARK: - Album Art Colors
private let albumColors: [Color] = [
    Color(red: 0.55, green: 0.22, blue: 0.62),
    Color(red: 0.85, green: 0.45, blue: 0.15),
    Color(red: 0.18, green: 0.42, blue: 0.72),
    Color(red: 0.75, green: 0.18, blue: 0.35),
    Color(red: 0.22, green: 0.58, blue: 0.52),
    Color(red: 0.90, green: 0.30, blue: 0.25),
    Color(red: 0.35, green: 0.25, blue: 0.65),
    Color(red: 0.20, green: 0.55, blue: 0.35),
]

// MARK: - Track Data
struct TrackInfo: Identifiable {
    let id = UUID()
    let title: String
    let artist: String
    let icon: String
    let color: Color
    let duration: String
}

private let allTracks: [TrackInfo] = [
    TrackInfo(title: "Midnight Drive", artist: "The Night Owls", icon: "moon.stars.fill", color: Color(red: 0.18, green: 0.12, blue: 0.45), duration: "3:42"),
    TrackInfo(title: "Golden Hour", artist: "Sunday Arcade", icon: "sun.max.fill", color: Color(red: 0.85, green: 0.55, blue: 0.15), duration: "4:08"),
    TrackInfo(title: "Slow Motion", artist: "Coastline", icon: "water.waves", color: Color(red: 0.12, green: 0.38, blue: 0.58), duration: "3:21"),
    TrackInfo(title: "Afterglow", artist: "Paper Planes", icon: "sparkles", color: Color(red: 0.65, green: 0.22, blue: 0.45), duration: "3:55"),
    TrackInfo(title: "Neon Lights", artist: "Electric Dreams", icon: "bolt.fill", color: Color(red: 0.72, green: 0.15, blue: 0.55), duration: "4:17"),
    TrackInfo(title: "Ocean Breeze", artist: "Waveshaper", icon: "wind", color: Color(red: 0.15, green: 0.52, blue: 0.68), duration: "3:33"),
    TrackInfo(title: "Daydream", artist: "Soft Focus", icon: "cloud.sun.fill", color: Color(red: 0.45, green: 0.62, blue: 0.78), duration: "4:25"),
    TrackInfo(title: "City Pulse", artist: "Metro Sound", icon: "building.2.fill", color: Color(red: 0.35, green: 0.25, blue: 0.55), duration: "3:48"),
]

private let recentMixes: [(String, String, Color, String)] = [
    ("Daily Mix 1", "The Night Owls, Coastline, Paper Planes", Color(red: 0.55, green: 0.22, blue: 0.62), "waveform"),
    ("Daily Mix 2", "Electric Dreams, Metro Sound", Color(red: 0.18, green: 0.42, blue: 0.72), "waveform"),
    ("Chill Hits", "Relax and unwind", Color(red: 0.22, green: 0.58, blue: 0.52), "leaf.fill"),
    ("Discover Weekly", "Your weekly mixtape of fresh music", spotifyGreen, "sparkle.magnifyingglass"),
    ("Release Radar", "Catch all the latest music", Color(red: 0.35, green: 0.65, blue: 0.35), "antenna.radiowaves.left.and.right"),
    ("Liked Songs", "248 songs", Color(red: 0.30, green: 0.25, blue: 0.75), "heart.fill"),
]

// MARK: - Album Art View
struct AlbumArt: View {
    let icon: String
    let color: Color
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size > 50 ? 6 : 4)
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Image(systemName: icon)
                .font(.system(size: size * 0.35, weight: .medium))
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Main Music View
struct MusicHomeView: View {
    let profileName: String
    @State private var selectedTab = 0
    @State private var isPlaying = false
    @State private var currentTrack = allTracks[0]
    @State private var progress: Double = 0.35
    @State private var showNowPlaying = false
    @State private var shuffleOn = false
    @State private var repeatOn = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                homeTab
                    .tabItem { Label("Home", systemImage: "house.fill") }
                    .tag(0)
                searchTab
                    .tabItem { Label("Search", systemImage: "magnifyingglass") }
                    .tag(1)
                libraryTab
                    .tabItem { Label("Your Library", systemImage: "books.vertical.fill") }
                    .tag(2)
            }
            .tint(.white)

            // Mini player bar
            miniPlayer
                .onTapGesture { showNowPlaying = true }
                .padding(.bottom, 49) // above tab bar
        }
        .fullScreenCover(isPresented: $showNowPlaying) {
            NowPlayingView(
                track: currentTrack,
                isPlaying: $isPlaying,
                progress: $progress,
                shuffleOn: $shuffleOn,
                repeatOn: $repeatOn,
                onDismiss: { showNowPlaying = false },
                onNext: { nextTrack() },
                onPrev: { prevTrack() }
            )
        }
    }

    // MARK: - Mini Player
    private var miniPlayer: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                AlbumArt(icon: currentTrack.icon, color: currentTrack.color, size: 40)

                VStack(alignment: .leading, spacing: 2) {
                    Text(currentTrack.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Text(currentTrack.artist)
                        .font(.system(size: 12))
                        .foregroundStyle(spotifyLightGray)
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    // device icon
                } label: {
                    Image(systemName: "hifispeaker.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(spotifyLightGray)
                }

                Button { isPlaying.toggle() } label: {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.white.opacity(0.3))
                        .frame(height: 2)
                    Rectangle()
                        .fill(.white)
                        .frame(width: geo.size.width * progress, height: 2)
                }
            }
            .frame(height: 2)
        }
        .background(spotifyPlayerBg)
    }

    // MARK: - Home Tab
    private var homeTab: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Top bar with greeting and icons
                    topBar
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 16)

                    // Filter chips
                    filterChips
                        .padding(.bottom, 16)

                    // Quick-access grid (2 columns)
                    quickAccessGrid
                        .padding(.horizontal, 16)
                        .padding(.bottom, 24)

                    // "Made For You" section
                    sectionHeader("Made For You")
                    horizontalScrollCards(items: [
                        ("Daily Mix 1", "The Night Owls, Coastline and more", Color(red: 0.55, green: 0.22, blue: 0.62), "waveform"),
                        ("Daily Mix 2", "Electric Dreams, Metro Sound and more", Color(red: 0.18, green: 0.42, blue: 0.72), "waveform"),
                        ("Discover Weekly", "Your weekly mixtape", spotifyGreen, "sparkle.magnifyingglass"),
                        ("Release Radar", "Catch the latest", Color(red: 0.35, green: 0.65, blue: 0.35), "antenna.radiowaves.left.and.right"),
                    ])
                    .padding(.bottom, 24)

                    // "Recently played" section
                    sectionHeader("Recently played")
                    horizontalScrollCards(items: [
                        ("Chill Vibes", "Relax and unwind", Color(red: 0.22, green: 0.58, blue: 0.52), "leaf.fill"),
                        ("Liked Songs", "248 songs", Color(red: 0.30, green: 0.25, blue: 0.75), "heart.fill"),
                        ("Road Trip", "Hits for the drive", Color(red: 0.85, green: 0.45, blue: 0.15), "car.fill"),
                        ("Focus Flow", "Music to concentrate", Color(red: 0.18, green: 0.42, blue: 0.72), "brain.head.profile.fill"),
                    ])
                    .padding(.bottom, 24)

                    // "Popular tracks" list
                    sectionHeader("Popular right now")
                    ForEach(Array(allTracks.prefix(5).enumerated()), id: \.element.id) { index, track in
                        trackRow(track: track, index: index + 1)
                    }
                    .padding(.horizontal, 16)

                    Spacer(minLength: 120)
                }
            }
            .background(
                LinearGradient(
                    colors: [currentTrack.color.opacity(0.35), spotifyBlack, spotifyBlack],
                    startPoint: .top,
                    endPoint: .center
                )
                .ignoresSafeArea()
            )
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var topBar: some View {
        HStack {
            Text(greetingText)
                .font(.system(size: 24, weight: .bold))

            Spacer()

            Button {} label: {
                Image(systemName: "bell")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
            }
            .padding(.trailing, 4)

            Button {} label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
            }
            .padding(.trailing, 4)

            Button {} label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
            }
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        else if hour < 17 { return "Good afternoon" }
        else { return "Good evening" }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chipButton("All", selected: true)
                chipButton("Music", selected: false)
                chipButton("Podcasts", selected: false)
                chipButton("Audiobooks", selected: false)
                chipButton("Wrapped", selected: false)
            }
            .padding(.horizontal, 16)
        }
    }

    private func chipButton(_ title: String, selected: Bool) -> some View {
        Text(title)
            .font(.system(size: 14, weight: .medium))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(selected ? spotifyGreen : spotifyCardGray)
            .foregroundStyle(selected ? .black : .white)
            .clipShape(Capsule())
    }

    private var quickAccessGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
            ForEach(recentMixes.prefix(6), id: \.0) { item in
                Button {
                    currentTrack = allTracks.randomElement()!
                    isPlaying = true
                } label: {
                    HStack(spacing: 0) {
                        ZStack {
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [item.2, item.2.opacity(0.6)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            Image(systemName: item.3)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(.white.opacity(0.9))
                        }
                        .frame(width: 56, height: 56)

                        Text(item.0)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .padding(.horizontal, 8)

                        Spacer(minLength: 0)
                    }
                    .frame(height: 56)
                    .background(spotifyCardGray)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 22, weight: .bold))
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
    }

    private func horizontalScrollCards(items: [(String, String, Color, String)]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(items, id: \.0) { item in
                    Button {
                        currentTrack = allTracks.randomElement()!
                        isPlaying = true
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            AlbumArt(icon: item.3, color: item.2, size: 150)
                            Text(item.0)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text(item.1)
                                .font(.system(size: 11))
                                .foregroundStyle(spotifyLightGray)
                                .lineLimit(2)
                                .frame(height: 28, alignment: .top)
                        }
                        .frame(width: 150)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func trackRow(track: TrackInfo, index: Int) -> some View {
        Button {
            currentTrack = track
            isPlaying = true
        } label: {
            HStack(spacing: 12) {
                Text("\(index)")
                    .font(.system(size: 15))
                    .foregroundStyle(spotifyLightGray)
                    .frame(width: 20, alignment: .center)

                AlbumArt(icon: track.icon, color: track.color, size: 48)

                VStack(alignment: .leading, spacing: 3) {
                    Text(track.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(currentTrack.title == track.title ? spotifyGreen : .white)
                        .lineLimit(1)
                    Text(track.artist)
                        .font(.system(size: 13))
                        .foregroundStyle(spotifyLightGray)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "ellipsis")
                    .font(.system(size: 16))
                    .foregroundStyle(spotifyLightGray)
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Search Tab
    private var searchTab: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Search")
                        .font(.system(size: 28, weight: .bold))
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 16)

                    // Search bar
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(spotifyBlack)
                        Text("What do you want to listen to?")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Color(red: 0.45, green: 0.45, blue: 0.45))
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)

                    Text("Browse all")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        browseTile("Pop", Color(red: 0.80, green: 0.25, blue: 0.55), "music.mic.circle.fill")
                        browseTile("Hip-Hop", Color(red: 0.85, green: 0.50, blue: 0.15), "headphones.circle.fill")
                        browseTile("Rock", Color(red: 0.75, green: 0.18, blue: 0.18), "guitars.fill")
                        browseTile("R&B", Color(red: 0.35, green: 0.20, blue: 0.60), "music.note.list")
                        browseTile("Podcasts", Color(red: 0.12, green: 0.52, blue: 0.35), "mic.fill")
                        browseTile("Indie", Color(red: 0.45, green: 0.55, blue: 0.65), "music.quarternote.3")
                        browseTile("Chill", Color(red: 0.18, green: 0.55, blue: 0.68), "leaf.fill")
                        browseTile("Focus", Color(red: 0.22, green: 0.35, blue: 0.62), "brain.head.profile.fill")
                        browseTile("Workout", Color(red: 0.85, green: 0.35, blue: 0.15), "figure.run")
                        browseTile("Party", Color(red: 0.68, green: 0.18, blue: 0.52), "party.popper.fill")
                    }
                    .padding(.horizontal, 16)

                    Spacer(minLength: 120)
                }
            }
            .background(spotifyBlack.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func browseTile(_ title: String, _ color: Color, _ icon: String) -> some View {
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

            // Rotated album art in corner
            Image(systemName: icon)
                .font(.system(size: 42))
                .foregroundStyle(.white.opacity(0.25))
                .rotationEffect(.degrees(25))
                .offset(x: 90, y: 50)
        }
        .frame(height: 100)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Library Tab
    private var libraryTab: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    HStack {
                        profileCircle
                        Text("Your Library")
                            .font(.system(size: 24, weight: .bold))
                        Spacer()

                        Button {} label: {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 20))
                                .foregroundStyle(.white)
                        }
                        .padding(.trailing, 8)

                        Button {} label: {
                            Image(systemName: "plus")
                                .font(.system(size: 24))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 12)

                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            chipButton("Playlists", selected: true)
                            chipButton("Artists", selected: false)
                            chipButton("Albums", selected: false)
                            chipButton("Podcasts & Shows", selected: false)
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 12)

                    // Sort row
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

                    // Playlist items
                    libraryRow(
                        title: "Liked Songs",
                        subtitle: "Playlist · 248 songs",
                        icon: "heart.fill",
                        color: LinearGradient(colors: [Color(red: 0.30, green: 0.25, blue: 0.75), Color(red: 0.45, green: 0.35, blue: 0.85)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        pinned: true
                    )
                    libraryRow(
                        title: "Daily Mix 1",
                        subtitle: "Playlist · The Night Owls, Coastline",
                        icon: "waveform",
                        color: LinearGradient(colors: [Color(red: 0.55, green: 0.22, blue: 0.62), Color(red: 0.65, green: 0.32, blue: 0.72)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        pinned: false
                    )
                    libraryRow(
                        title: "Chill Vibes",
                        subtitle: "Playlist · Waveshaper, Soft Focus",
                        icon: "leaf.fill",
                        color: LinearGradient(colors: [Color(red: 0.22, green: 0.58, blue: 0.52), Color(red: 0.32, green: 0.68, blue: 0.62)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        pinned: false
                    )
                    libraryRow(
                        title: "Road Trip",
                        subtitle: "Playlist · Sunday Arcade, Paper Planes",
                        icon: "car.fill",
                        color: LinearGradient(colors: [Color(red: 0.85, green: 0.45, blue: 0.15), Color(red: 0.95, green: 0.55, blue: 0.25)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        pinned: false
                    )
                    libraryRow(
                        title: "Focus Flow",
                        subtitle: "Playlist · Soft Focus, Daydream",
                        icon: "brain.head.profile.fill",
                        color: LinearGradient(colors: [Color(red: 0.18, green: 0.42, blue: 0.72), Color(red: 0.28, green: 0.52, blue: 0.82)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        pinned: false
                    )
                    libraryRow(
                        title: "Workout Energy",
                        subtitle: "Playlist · Electric Dreams, City Pulse",
                        icon: "figure.run",
                        color: LinearGradient(colors: [Color(red: 0.85, green: 0.35, blue: 0.15), Color(red: 0.95, green: 0.45, blue: 0.25)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        pinned: false
                    )
                    libraryRow(
                        title: "Late Night",
                        subtitle: "Playlist · The Night Owls, Metro Sound",
                        icon: "moon.stars.fill",
                        color: LinearGradient(colors: [Color(red: 0.12, green: 0.12, blue: 0.35), Color(red: 0.22, green: 0.22, blue: 0.45)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        pinned: false
                    )

                    Spacer(minLength: 120)
                }
            }
            .background(spotifyBlack.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func libraryRow(title: String, subtitle: String, icon: String, color: LinearGradient, pinned: Bool) -> some View {
        Button {
            currentTrack = allTracks.randomElement()!
            isPlaying = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(.white.opacity(0.9))
                }
                .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    HStack(spacing: 4) {
                        if pinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(spotifyGreen)
                        }
                        Text(subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(spotifyLightGray)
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

    private var profileCircle: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.45, green: 0.35, blue: 0.15))
                .frame(width: 32, height: 32)
            Text(String(profileName.prefix(1).uppercased()))
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
        }
    }

    // MARK: - Track Controls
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

// MARK: - Now Playing Full Screen
struct NowPlayingView: View {
    let track: TrackInfo
    @Binding var isPlaying: Bool
    @Binding var progress: Double
    @Binding var shuffleOn: Bool
    @Binding var repeatOn: Bool
    let onDismiss: () -> Void
    let onNext: () -> Void
    let onPrev: () -> Void

    @State private var volume: Double = 0.65

    var body: some View {
        ZStack {
            // Background gradient from album art color
            LinearGradient(
                colors: [track.color, track.color.opacity(0.3), Color.black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button { onDismiss() } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("PLAYING FROM PLAYLIST")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.7))
                        Text("Daily Mix 1")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Button {} label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 20))
                            .foregroundStyle(.white)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                Spacer()

                // Album art
                AlbumArt(icon: track.icon, color: track.color, size: 320)
                    .shadow(color: .black.opacity(0.5), radius: 30, y: 20)
                    .padding(.horizontal, 32)

                Spacer()

                // Track info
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

                // Progress bar
                VStack(spacing: 6) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.white.opacity(0.3))
                                .frame(height: 4)
                            Capsule()
                                .fill(.white)
                                .frame(width: geo.size.width * progress, height: 4)
                            Circle()
                                .fill(.white)
                                .frame(width: 12, height: 12)
                                .offset(x: geo.size.width * progress - 6)
                        }
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    progress = max(0, min(1, value.location.x / geo.size.width))
                                }
                        )
                    }
                    .frame(height: 12)

                    HStack {
                        Text(timeString(progress * 228))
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
                            .foregroundStyle(shuffleOn ? spotifyGreen : .white.opacity(0.7))
                    }

                    Button { onPrev() } label: {
                        Image(systemName: "backward.end.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.white)
                    }

                    Button { isPlaying.toggle() } label: {
                        ZStack {
                            Circle()
                                .fill(.white)
                                .frame(width: 64, height: 64)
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
                            .foregroundStyle(repeatOn ? spotifyGreen : .white.opacity(0.7))
                    }
                }
                .padding(.bottom, 20)

                // Volume slider
                HStack(spacing: 10) {
                    Image(systemName: "speaker.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.6))
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.white.opacity(0.3))
                                .frame(height: 4)
                            Capsule()
                                .fill(.white)
                                .frame(width: geo.size.width * volume, height: 4)
                        }
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    volume = max(0, min(1, value.location.x / geo.size.width))
                                }
                        )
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

    private func timeString(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}
