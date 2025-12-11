import SwiftUI

struct ConfirmStep2View: View {
    var onConfirm: () -> Void
    var onBack: () -> Void
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                Text(Localization.cancelAccountStep2Title.localizedString)
                    .font(.roboto(.medium, size: 14.h))
                    .padding(.top, 17.h)
                Text(Localization.cancelAccountStep2Notice.localizedString)
                    .font(.roboto(.regular, size: 14.h))
                    .kerning(-0.24)
                    .lineSpacing(1.5.h)
                    .padding(.top, 13.5.h)
                Text(Localization.cancelAccountStep2Note.localizedString)
                    .font(.roboto(.medium, size: 14.h))
                    .padding(.top, 13.5.h)
                Text(Localization.cancelAccountStep2Description.localizedString)
                    .font(.roboto(.regular, size: 14.h))
                    .kerning(-0.24)
                    .lineSpacing(1.5.h)
                    .padding(.top, 13.5.h)
                VStack(alignment: .leading, spacing: 4.5.h) {
                    Text(Localization.cancelAccountStep2Detail1.localizedString)
                        .kerning(-0.24)
                    Text(Localization.cancelAccountStep2Detail2.localizedString)
                        .kerning(-0.24)
                    Text(Localization.cancelAccountStep2Detail3.localizedString)
                        .kerning(-0.24)
                    Text(Localization.cancelAccountStep2Detail4.localizedString)
                        .kerning(-0.24)
                    Text(Localization.cancelAccountStep2Detail5.localizedString)
                        .kerning(-0.24)
                    Text(Localization.cancelAccountStep2Detail6.localizedString)
                        .kerning(-0.24)
                    Text(Localization.cancelAccountStep2Detail7.localizedString)
                        .kerning(-0.24)
                    Text(Localization.cancelAccountStep2Detail8.localizedString)
                        .kerning(-0.24)
                }
                .padding(.top, 4.5.h)
                .font(.roboto(.regular, size: 14.h))
                .lineSpacing(1.5.h)
                .foregroundColor(.black)
                Color.clear.frame(height: 48.h)
                HStack {
                    Spacer()
                    Button(action: onConfirm) {
                        Text(Localization.cancelAccountStep2ConfirmButton.localizedString)
                            .font(.roboto(.semiBold, size: 18))
                            .foregroundColor(.white)
                            .frame(width: 342.w, height: 50.h)
                            .background(ColorDefine.blue19A4FA.color)
                            .cornerRadius(5)
                    }
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 16.w)
        .padding(.vertical, 10.h)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .padding(.bottom, -20)
        )
    }
    } 
