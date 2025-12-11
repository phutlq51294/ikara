//
//  ScoreProgressBar.swift
//  IKara
//
//  Created by admin on 18/11/25.
//

import SwiftUI

struct ScoreProgressBar: View {
    var score: CGFloat
    var hasAnimation: Bool = true
    var totalWidth: CGFloat = 330.w
    let height: CGFloat = 18
    
    var clampedScore: CGFloat {
        min(max(score, 0), 100)
    }
    
    var scoreWidth: CGFloat {
        clampedScore / 100 * totalWidth
    }
    
    var body: some View {
        ZStack(alignment: .leading) {
            Color.white.opacity(0.2)
                .frame(width: totalWidth, height: height)
                .cornerRadius(30)
            ColorDefine.blue19A4FA.color
                .frame(width: scoreWidth, height: height)
                .cornerRadius(9, corners: [.topLeft, .bottomLeft])
                .animation(hasAnimation ? .easeInOut(duration: 1) : nil, value: clampedScore)
            
            rangeScore(totalWidth: totalWidth, height: height)

            if clampedScore <= 38 {
                createText("C", position: 35.91, totalWidth: totalWidth, height: height)
            }

            if clampedScore <= 40 {
                createText("B", position: 62.27, totalWidth: totalWidth, height: height)
            }

            if clampedScore <= 70 {
                createText("A", position: 84.39, totalWidth: totalWidth, height: height)
            }

            if clampedScore <= 90 {
                createText("A+", position: 96.82, totalWidth: totalWidth, height: height)
            }

            if clampedScore > 10 {
                Text("\(Int(clampedScore))")
                    .font(.roboto(.regular, size: 10))
                    .foregroundColor(.white)
                    .padding(.leading, 5)
            }
            
            if clampedScore > 38 {
                currentScoreView(
                    scoreToGrade(score: clampedScore),
                    position: 35.91,
                    totalWidth: totalWidth,
                    height: height
                )
            }
        }
        .frame(width: totalWidth, height: height)
        .cornerRadius(30)
    }

    private func createText(
        _ text: String,
        position: CGFloat,
        totalWidth: CGFloat,
        height: CGFloat,
        textColor: Color = .white
    ) -> some View {
        Text(text)
            .font(.roboto(.regular, size: 10))
            .foregroundColor(textColor)
            .position(x: position / 100 * totalWidth, y: height / 2)
    }
    
    private func currentScoreView(
        _ text: String,
        position: CGFloat,
        totalWidth: CGFloat,
        height: CGFloat
    ) -> some View {
        Text(text)
            .font(.roboto(.black, size: 10))
            .foregroundColor(.white)
            .position(x: position / 100 * totalWidth, y: height / 2)
    }

    private func scoreToGrade(score: CGFloat) -> String {
        switch score {
        case 0..<41:
            return "C"
        case 41..<71:
            return "B"
        case 71..<91:
            return "A"
        case 91...100:
            return "A +"
        default:
            return ""
        }
    }

    private func rangeScore(totalWidth: CGFloat, height: CGFloat) -> some View {
        
        let div1XPos = 38.18 / 100 * totalWidth
        let div2XPos = 64.55 / 100 * totalWidth
        let div3XPos = 86.66 / 100 * totalWidth
        
        let divYPos = height / 2
        
        let bgColor = ColorDefine.D9D9D9.color
        
        let fillDivColor = Color.clear
    
        return Group {
            (scoreWidth > div1XPos ? fillDivColor : bgColor).frame(width: 0.5, height: height)
                .position(x: div1XPos, y: divYPos)
            (scoreWidth > div2XPos ? fillDivColor : bgColor).frame(width: 0.5, height: height)
                .position(x: div2XPos, y: divYPos)
            (scoreWidth > div3XPos ? fillDivColor : bgColor).frame(width: 0.5, height: height)
                .position(x: div3XPos, y: divYPos)
        }
    }
}

#Preview {
    ScoreProgressBar(score: 50)
        .background(Color.gray)
}
