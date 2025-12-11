//
//  StatisticColumn.swift
//  IKara
//
//  Created by MTDU on 10/7/25.
//

import SwiftUI

// MARK: - Statistic Column
struct StatisticColumn: View {
    let value: Int
    let label: String
    let valueColor: Color
    
    var body: some View {
        VStack(spacing: 8.w) {
            Text("\(value)")
                .font(.roboto(.bold, size: 24))
                .foregroundColor(valueColor)
            
            Text(label)
                .font(.roboto(.bold, size: 16))
                .foregroundColor(valueColor)
        }
        .frame(maxWidth: .infinity)
    }
}
