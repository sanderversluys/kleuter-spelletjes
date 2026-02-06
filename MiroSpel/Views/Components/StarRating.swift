import SwiftUI

struct StarRating: View {
    let count: Int
    let maxStars: Int

    init(count: Int, maxStars: Int = 3) {
        self.count = count
        self.maxStars = maxStars
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<maxStars, id: \.self) { index in
                Image(systemName: index < count ? "star.fill" : "star")
                    .foregroundStyle(index < count ? .yellow : .gray.opacity(0.3))
                    .font(.title3)
            }
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        StarRating(count: 0)
        StarRating(count: 1)
        StarRating(count: 2)
        StarRating(count: 3)
    }
}
