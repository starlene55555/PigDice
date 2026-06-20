//
//  ContentView.swift
//  Pig Dice
//
//  Created by Crystal Tang on 2026/5/7.
//

import SwiftUI

struct ContentView: View {
    // 💡 改用數字記錄當前畫面 (0: 主畫面, 1: 準備大廳, 2: 遊戲畫面)
    @State private var currentScreen = 0
    
    // 💡 建立全域的數據經理
    @StateObject private var manager = GameManager()

    var body: some View {
        ZStack {
            switch currentScreen {
            case 0:
                // 🏠 階段 0：主畫面
                HomeView(currentScreen: $currentScreen)
                    .transition(.opacity)
                
            case 1:
                // 📝 階段 1：準備大廳（傳入經理與畫面控制）
                GamePrepView(manager: manager, currentScreen: $currentScreen)
                    .transition(.move(edge: .trailing))
                
            case 2:
                // 🎲 階段 2：遊戲畫面（傳入經理與畫面控制）
                GameView(manager: manager, currentScreen: $currentScreen)
                    .transition(.move(edge: .trailing))
                
            default:
                Text("未知畫面")
            }
        }
    }
}

struct HomeView: View {
    
    @Binding var currentScreen: Int
    var body: some View {
        
        VStack {
            Text("遊戲大廳").font(.largeTitle)
            Button("開始遊戲") {
                currentScreen = 1
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.gray.opacity(0.2))
    }
}

#Preview {
    ContentView()
}
