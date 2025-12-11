import SwiftUI

struct ConfirmationContentView: View {
    @Binding var selectedOption1: Bool
    @Binding var selectedOption2: Bool
    @Binding var selectedOption3: Bool
    @Binding var selectedOption4: Bool
    @Binding var selectedOption5: Bool
    var onNext: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()
                .frame(height: 15.h)
            ConfirmationHeaderView()
            Spacer()
                .frame(height: 13.h)
            Option1View(isSelected: selectedOption1, onToggle: { selectedOption1.toggle() })
            Spacer()
                .frame(height: 10.h)
            Option2View(isSelected: selectedOption2, onToggle: { selectedOption2.toggle() })
            Spacer()
                .frame(height: 13.h)
            Option3View(isSelected: selectedOption3, onToggle: { selectedOption3.toggle() })
            Spacer()
                .frame(height: 12.5.h)
            Option4View(isSelected: selectedOption4, onToggle: { selectedOption4.toggle() })
            Spacer()
                .frame(height: 11.5.h)
            Option5View(isSelected: selectedOption5, onToggle: { selectedOption5.toggle() })
            Spacer()
            NextButtonView(
                isEnabled: selectedOption1 && selectedOption2 && selectedOption3 && selectedOption4 && selectedOption5,
                onNext: onNext
            )
            .padding(.bottom, 70.h)
        }
        .padding(.horizontal, 15.w)
        .padding(.top, 10.h)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .padding(.bottom, -20)
        )
        .edgesIgnoringSafeArea(.all)
    }
}

struct ConfirmationHeaderView: View {
    var body: some View {
        Text(Localization.cancelAccountHeader.localizedString)
            .font(.roboto(.regular, size: 14.h))
            .kerning(-0.24)
            .offset(x: 0.1.w)
            .lineSpacing(3.5.h)
            .frame(height: 40.h)
    }
}

struct Option1View: View {
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            (isSelected
            ? Img.icSelected.image
            : Img.icUnSelected.image)
            .resizable()
            .offset(x: 1.w)
            .frame(width: 16.h, height: 16.h)
            .onTapGesture(perform: onToggle)
            Spacer()
                .frame(width: 10.w)
            VStack(alignment: .leading, spacing: 0) {
                Text(Localization.cancelAccountOption1Title.localizedString)
                    .font(.roboto(.medium, size: 14.h))
                    .foregroundColor(.black)
                    .onTapGesture(perform: onToggle)
                Spacer()
                    .frame(height: 9.5.h)
                JustifiedText(
                    text: Localization.cancelAccountOption1Detail.localizedString,
                    font: .roboto(.regular, size: 14.h),
                    characterSpacing: -0.24,
                    lineSpacing: 1.75.h,
                    textColor: .gray
                )
                .frame(width: 356.w, height: 78.h)
            }
            .frame(width: 356.w)
        }
    }
}

struct Option2View: View {
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            (isSelected
            ? Img.icSelected.image
            : Img.icUnSelected.image)
            .resizable()
            .offset(x: 1.w)
            .frame(width: 16.h, height: 16.h)
            .onTapGesture(perform: onToggle)
            Spacer()
                .frame(width: 10.w)
            VStack(alignment: .leading, spacing: 0) {
                Text(Localization.cancelAccountOption2Title.localizedString)
                    .font(.roboto(.medium, size: 14.h))
                    .foregroundColor(.black)
                    .onTapGesture(perform: onToggle)
                Spacer()
                    .frame(height: 12.5.h)
                JustifiedText(
                    text: Localization.cancelAccountOption2Detail.localizedString,
                    font: .roboto(.regular, size: 14.h),
                    characterSpacing: -0.24,
                    lineSpacing: 1.75.h,
                    textColor: .gray
                )
                .frame(width: 356.w, height: 54.h)
            }
            .frame(width: 356.w)
        }
    }
}

struct Option3View: View {
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            (isSelected
            ? Img.icSelected.image
            : Img.icUnSelected.image)
            .resizable()
            .offset(x: 1.w)
            .frame(width: 16.h, height: 16.h)
            .onTapGesture(perform: onToggle)
            Spacer()
                .frame(width: 10.w)
            VStack(alignment: .leading, spacing: 0) {
                Text(Localization.cancelAccountOption3Title.localizedString)
                    .font(.roboto(.medium, size: 14.h))
                    .foregroundColor(.black)
                    .onTapGesture(perform: onToggle)
                Spacer()
                    .frame(height: 13.h)
                JustifiedText(
                    text: Localization.cancelAccountOption3Detail.localizedString,
                    font: .roboto(.regular, size: 14.h),
                    characterSpacing: -0.24,
                    lineSpacing: 1.75.h,
                    textColor: .gray
                )
                .frame(width: 356.w, height: 36.h)
            }
            .frame(width: 356.w)
        }
    }
}

struct Option4View: View {
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            (isSelected
            ? Img.icSelected.image
            : Img.icUnSelected.image)
            .resizable()
            .offset(x: 1.w)
            .frame(width: 16.h, height: 16.h)
            .onTapGesture(perform: onToggle)
            Spacer()
                .frame(width: 10.w)
            VStack(alignment: .leading, spacing: 0) {
                Text(Localization.cancelAccountOption4Title.localizedString)
                    .font(.roboto(.medium, size: 14.h))
                    .foregroundColor(.black)
                    .onTapGesture(perform: onToggle)
            }
        }
    }
}

struct Option5View: View {
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            (isSelected
            ? Img.icSelected.image
            : Img.icUnSelected.image)
            .resizable()
            .offset(x: 1.w)
            .frame(width: 16.h, height: 16.h)
            .onTapGesture(perform: onToggle)
            Spacer()
                .frame(width: 10.w)
            VStack(alignment: .leading, spacing: 0) {
                Text(Localization.cancelAccountOption5Title.localizedString)
                    .font(.roboto(.medium, size: 14.h))
                    .foregroundColor(.black)
                    .onTapGesture(perform: onToggle)
            }
        }
    }
}

struct NextButtonView: View {
    let isEnabled: Bool
    let onNext: () -> Void

    var body: some View {
        HStack {
            Spacer()
            Button(action: onNext) {
                Text(Localization.cancelAccountNextButton.localizedString)
                    .font(.roboto(.semiBold, size: 18))
                    .foregroundColor(.white)
                    .frame(width: 342.w, height: 50.h)
                    .background(
                        isEnabled
                        ? ColorDefine.blue19A4FA.color
                        : Color.gray.opacity(0.3)
                    )
                    .cornerRadius(5)
            }
            .disabled(!isEnabled)
            Spacer()
        }
    }
}
