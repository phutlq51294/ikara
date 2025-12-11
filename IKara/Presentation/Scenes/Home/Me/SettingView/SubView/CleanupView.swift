import SwiftUI

struct CleanupItem {
    let type: CleanupType
    let title: String
    var size: String
}

struct CleanupView: View {
    @State private var selectedType: CleanupType = .junk
    @State private var items: [CleanupItem] = CleanupView.defaultItemsWithFakeSize()
    var onBack: (() -> Void)?
    
    static func fakeSize(for type: CleanupType) -> String {
        switch type {
        case .junk: return "0 MB"
        case .beat: return "0 MB"
        case .unprocessed: return "0 MB"
        }
    }
    
    static func defaultItemsWithFakeSize() -> [CleanupItem] {
        return [
            CleanupItem(
                type: .junk,
                title: Localization.junkFiles.localizedString,
                size: fakeSize(for: .junk)
            ),
            CleanupItem(
                type: .beat,
                title: Localization.beatFiles.localizedString,
                size: fakeSize(for: .beat)
            ),
            CleanupItem(
                type: .unprocessed,
                title: Localization.unprocessedRecordings.localizedString,
                size: fakeSize(for: .unprocessed)
            )
        ]
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Button(action: {
                    if let onBack = onBack {
                        onBack()
                    }
                }) {
                    Img.icBack.image
                        .resizable()
                        .scaledToFit()
                        .offset(x: 1.w)
                        .frame(width: 11.w, height: 17.h)
                        .foregroundColor(.black)
                }
                Spacer()
                    .frame(width: 22.w)
                Text(Localization.cleanupTitle.localizedString)
                    .font(.roboto(.medium, size: 16.h))
                    .offset(y: 2.h)
            }
            .padding(.top, 68.h)
            
            Spacer()
                .frame(height: 23.h)
            
            ForEach(items, id: \.type) { item in
                HStack {
                    (selectedType == item.type
                        ? Img.icSelected.image
                        : Img.icUnSelected.image
                    )
                    .resizable()
                    .frame(width: 16.w, height: 16.h)
                    .onTapGesture {
                        selectedType = item.type
                    }
                    Spacer()
                        .frame(width: 15.w)
                    Text(item.title)
                        .font(.roboto(.regular, size: 14.h))
                        .foregroundColor(.black)
                        .onTapGesture {
                            selectedType = item.type
                        }
                    Spacer()
                    Text(item.size)
                        .font(.roboto(.regular, size: 14.h))
                        .foregroundColor(.black)
                        .offset(x: -4.w)
                }
                .frame(height: 16.h)
                .offset(x: 2.w)
                Spacer()
                    .frame(height: 34.h)
            }
            
            Spacer()
                .frame(height: 95.h)
            
            Button(action: {
                if let onBack = onBack {
                    onBack()
                }
            }) {
                Text(Localization.deleteButton.localizedString)
                    .font(.roboto(.medium, size: 18.h))
                    .foregroundColor(.white)
                    .frame(width: 382.w, height: 50.h)
                    .background(ColorDefine.blue19A4FA.color)
                    .cornerRadius(24)
            }
            .offset(x: 2.w)
            Spacer()
        }
        .padding(.horizontal, 14.w)
        .background(Color.white)
        .edgesIgnoringSafeArea(.all)
    }
}

enum CleanupType: CaseIterable {
    case junk, beat, unprocessed
}

struct CleanupView_Previews: PreviewProvider {
    static var previews: some View {
        CleanupView(onBack: { })
    }
}
