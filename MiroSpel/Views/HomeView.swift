import SwiftUI

struct HomeView: View {
    @EnvironmentObject var progress: PlayerProgress
    @ObservedObject private var speech = SpeechManager.shared
    @State private var showVoiceAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection

                    if speech.needsVoiceDownload {
                        voiceBanner
                    }

                    categoriesGrid
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [.blue.opacity(0.1), .purple.opacity(0.1), .orange.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                speech.refreshVoice()
            }
            .alert("Betere stem downloaden", isPresented: $showVoiceAlert) {
                Button("Open Instellingen") {
                    if let url = URL(string: "App-prefs:ACCESSIBILITY&path=SPEECH_TITLE") {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Later", role: .cancel) {}
            } message: {
                Text("1. Tik op \"Stemmen\"\n2. Kies \"Nederlands\" → \"Nederlands (België)\"\n3. Download \"Ellen (Verbeterd)\"\n\nKom daarna terug naar de app.")
            }
        }
    }

    private var voiceBanner: some View {
        Button {
            showVoiceAlert = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "speaker.wave.2.bubble.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Stem verbeteren")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                    Text("Download een mooiere Vlaamse stem")
                        .font(.system(size: 14, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(.orange.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Miro's Speelwereld")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text("\(progress.totalStars()) sterren")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }

    private var categoriesGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            ForEach(GameCategory.allCases) { category in
                NavigationLink(value: category) {
                    CategoryCard(category: category)
                }
                .buttonStyle(.plain)
            }
        }
        .navigationDestination(for: GameCategory.self) { category in
            CategoryView(category: category)
        }
    }
}

private struct CategoryCard: View {
    let category: GameCategory

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: category.icon)
                .font(.system(size: 40))
                .foregroundStyle(.white)
                .frame(width: 80, height: 80)
                .background(category.color.gradient, in: RoundedRectangle(cornerRadius: 20))

            Text(category.rawValue)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(category.color.opacity(0.3), lineWidth: 2)
        )
    }
}

#Preview {
    HomeView()
        .environmentObject(PlayerProgress())
}
