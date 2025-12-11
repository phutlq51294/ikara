import SwiftUI

struct ReportBugView: View {
    @State private var selectedType: BugType = .beat
    @State private var description: String = ""
    @State private var showDescriptionPopup: Bool = false
    let onTap: VoidCallBack
    @State private var maxLength: Int = 200
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            ColorDefine.purple170E42.color.edgesIgnoringSafeArea(.all)
          
            VStack {
                HeaderView(
                    onTap: {
                        onTap()
                    },
                    title: Localization.reportBugTitle.localizedString
                )
                .padding(.top, ScreenUtils.legacyStackTopInset)
                .padding(.bottom, 21.h)
                VStack(alignment: .leading) {

                    ForEach(BugType.allCases, id: \.self) { type in
                        Color.blue.frame(height: 0.h)
                        HStack {
                            (selectedType == type
                             ? Img.icSelectedPurple.image
                             : Img.icUnSelected.image
                            )
                            .resizable()
                            .frame(width: 16.w, height: 16.w)
                            .onTapGesture {
                                selectedType = type
                            }
                            
                            Text(type.title)
                                .padding(.leading, 7.w)
                                .font(.roboto(.regular, size: 14))
                                .foregroundColor(.white)
                                .onTapGesture {
                                    selectedType = type
                                }
                        }
                        Color.clear.frame(height: 12.h)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                UIApplication.shared.closeKeyboard()
                            }
                    }
                    
                    Text(Localization.detailedDescription.localizedString)
                        .font(.roboto(.medium, size: 14))
                        .foregroundColor(.white)
                        .padding(.top, 11.h)
                        .onTapGesture {
                            UIApplication.shared.closeKeyboard()
                        }
                    
                    Color.clear.frame(height: 2.h)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            UIApplication.shared.closeKeyboard()
                        }
                    
                    ZStack(alignment: .bottomTrailing) {
                        ScrollView {
                            ReportBugTextView(text: $description, textColor: UIColor.white)
                                .padding(.all, 12)
                                .frame(height: 79.h)
                        }
                        Text(
                            String(
                                format: Localization.characterCountFormat.localizedString,
                                description.count,
                                maxLength
                            )
                        )
                        .font(.roboto(.regular, size: 12))
                        .foregroundColor(Color.white)
                        .padding(.trailing, 12.w)
                        .padding(.bottom, 12.h)
                    }
         
                    .background(
                        ColorDefine.grayF6F6F6.color.opacity(0.2)
                            .onTapGesture {
                                UIApplication.shared.closeKeyboard()
                            }
                    )
                    .cornerRadius(10)
                    .frame(height: 79.h)
                    Spacer().onTapGesture {
                        UIApplication.shared.closeKeyboard()
                    }
                        
                    HStack {
                        Spacer()
                        Button(action: {
                            ToastUtils.showToastMessage(message: Localization.sendReportBug.localizedString)
                            onTap()
                        }) {
                            Text(Localization.sendButton.localizedString)
                                .font(.roboto(.semiBold, size: 18))
                                .foregroundColor(.white)
                                .frame(width: 342.w, height: 50.h)
                                .background(ColorDefine.blue19A4FA.color)
                                .cornerRadius(5)
                        }
                        .padding(.bottom, 36.h)
                        Spacer()
                    }
                }

                .padding(.horizontal, 16.w)
            }
        }
    }
}

enum BugType: CaseIterable {
    case beat, app, security, other
    
    var title: String {
        switch self {
        case .beat: return Localization.beatBug.localizedString
        case .app: return Localization.appBug.localizedString
        case .security: return Localization.securityBug.localizedString
        case .other: return Localization.otherBug.localizedString
        }
    }
}

struct ReportBugView_Previews: PreviewProvider {
    static var previews: some View {
        ReportBugView(onTap: { })
    }
}
