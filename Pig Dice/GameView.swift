//
//  GameView.swift
//  Pig Dice
//
//  Created by Crystal Tang on 2026/5/28.
//

import SwiftUI

struct GameView: View {
    @ObservedObject var manager: GameManager
    @Binding var currentScreen: Int
    
    // 遊戲運行中的狀態變數
    @State private var currentTurnIndex = 0        // 目前輪到第幾個玩家
    @State private var currentTurnScore = 0        // 當前波段（暫存）分數
    @State private var currentDiceValue = 1         // 當前骰子點數
    @State private var isRollingAnimation = false   // 骰子動畫開關
    @State private var gameOverMessage: String? = nil // 獲勝公告
    
    // 獲勝目標分數（可自行修改，例如 100）
    let targetScore = 100

    // 當前正在行動的玩家物件
    private var currentPlayer: Player {
        manager.activePlayers[currentTurnIndex]
    }

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // ----------------------------------------------------
                // 1. 頂部：大廳與主舞台 (目前行動玩家佔據 65% 空間)
                // ----------------------------------------------------
                VStack(spacing: 20) {
                    Text("🏆 目標分數：\(targetScore) 分")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.secondary.opacity(0.1))
                        .clipShape(Capsule())
                    
                    // 行動者名稱
                    HStack {
                        if currentPlayer.isBot {
                            Image(systemName: "cpu")
                                .foregroundColor(.purple)
                        }
                        Text(currentPlayer.name)
                            .font(.system(size: 34, weight: .black, design: .rounded))
                    }
                    
                    // 分數看板
                    HStack(spacing: 40) {
                        VStack {
                            Text("總分數")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("\(currentPlayer.wins)") // 暫借 wins 欄位當作此局的累計總分
                                .font(.system(size: 44, weight: .bold))
                        }
                        
                        VStack {
                            Text("本回合暫存")
                                .font(.subheadline)
                                .foregroundColor(.red)
                            Text("\(currentTurnScore)")
                                .font(.system(size: 44, weight: .bold))
                                .foregroundColor(.red)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                    
                    // 🎲 骰子顯示區
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.orange)
                            .frame(width: 100, height: 100)
                            .shadow(radius: 5)
                        
                        Text(diceIcon(for: currentDiceValue))
                            .font(.system(size: 60))
                            .rotationEffect(.degrees(isRollingAnimation ? 360 : 0))
                    }
                    .padding(.vertical, 10)
                    
                    // 控制按鈕區（如果目前是電腦，就把按鈕隱藏防止人類幫它按）
                    if !currentPlayer.isBot {
                        HStack(spacing: 30) {
                            Button(action: { rollDice() }) {
                                Label("繼續擲", systemImage: "arrow.clockwise.trianglebadge.exclamationmark")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(width: 140)
                                    .background(Color.blue)
                                    .clipShape(Capsule())
                            }
                            .disabled(isRollingAnimation)
                            
                            Button(action: { holdScore() }) {
                                Label("見好就收 (Hold)", systemImage: "arrow.down.square.fill")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(width: 160)
                                    .background(currentTurnScore == 0 ? Color.gray : Color.green)
                                    .clipShape(Capsule())
                            }
                            .disabled(currentTurnScore == 0 || isRollingAnimation)
                        }
                    } else {
                        // 電腦行動提示
                        Text("🤖 電腦思考算計中...")
                            .font(.headline)
                            .foregroundColor(.purple)
                            .italic()
                            .onAppear {
                                // 💡 觸發電腦自動AI邏輯
                                triggerBotAI()
                            }
                    }
                }
                .frame(maxHeight: .infinity)
                .background(currentPlayer.isBot ? Color.purple.opacity(0.05) : Color.blue.opacity(0.05))
                
                Divider()
                
                // ----------------------------------------------------
                // 2. 底部：觀眾席 (其他等待玩家卡片 佔據 35% 空間)
                // ----------------------------------------------------
                VStack(alignment: .leading) {
                    Text("等待中的玩家戰況")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                        .padding(.top, 10)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(0..<manager.activePlayers.count, id: \.self) { index in
                                let player = manager.activePlayers[index]
                                
                                // 卡片排版
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(player.name)
                                            .font(.subheadline)
                                            .bold()
                                        if player.isBot { Image(systemName: "cpu").font(.caption) }
                                    }
                                    Text("\(player.wins) 分")
                                        .font(.title3)
                                        .bold()
                                }
                                .padding()
                                .frame(width: 120, height: 80)
                                // 💡 高亮標示目前輪到誰
                                .background(index == currentTurnIndex ? Color.orange.opacity(0.2) : Color(.secondarySystemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(index == currentTurnIndex ? Color.orange : Color.clear, lineWidth: 2)
                                )
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 20)
                }
                .frame(height: 140)
                .background(Color(.systemGroupedBackground))
            }
            
            // 系統主選單按鈕（右上角）
            VStack {
                HStack {
                    Spacer()
                    Button(action: { currentScreen = 0 }) {
                        Image(systemName: "house.fill")
                            .padding(10)
                            .background(Color.primary.opacity(0.1))
                            .clipShape(Circle())
                    }
                    .padding()
                }
                Spacer()
            }
            
            // 💡 勝利大彈窗
            if let message = gameOverMessage {
                Color.black.opacity(0.5).ignoresSafeArea()
                VStack(spacing: 20) {
                    Text("🎉 遊戲結束 🎉")
                        .font(.title)
                        .bold()
                    Text(message)
                        .font(.headline)
                    Button("回大廳") {
                        currentScreen = 0
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(30)
                .background(Color(.systemBackground))
                .cornerRadius(20)
                .shadow(radius: 10)
            }
        }
        .onAppear {
            // 初始化遊戲：把暫存當作此局總分的欄位（wins）全部歸零
            for i in manager.activePlayers.indices {
                manager.activePlayers[i].wins = 0
            }
        }
    }
    
    // ----------------------------------------------------
    // 核心遊戲邏輯 函式區
    // ----------------------------------------------------
    
    // 擲骰子動作
    private func rollDice() {
        withAnimation(.linear(duration: 0.2)) {
            isRollingAnimation = true
        }
        
        // 模擬骰子轉動延遲
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            isRollingAnimation = false
            currentDiceValue = Int.random(in: 1...6)
            
            if currentDiceValue == 1 {
                // 💥 踩到地雷 1，暫存分數歸零，強行換人！
                currentTurnScore = 0
                nextTurn()
            } else {
                // 累積暫存分數
                currentTurnScore += currentDiceValue
                
                // 如果是電腦在擲，擲完要看他想不想繼續
                if currentPlayer.isBot {
                    triggerBotAI()
                }
            }
        }
    }
    
    // 儲存分數動作 (Hold)
    private func holdScore() {
        // 把暫存分數加到該名玩家的總分(wins)中
        manager.activePlayers[currentTurnIndex].wins += currentTurnScore
        currentTurnScore = 0
        
        // 判斷是否有人破關
        if manager.activePlayers[currentTurnIndex].wins >= targetScore {
            // 💡 呼叫你原本 GameManager 的後台系統，真正累計此真人的歷史總勝場！
            manager.recordMatchResult(winnerName: currentPlayer.name)
            gameOverMessage = "🥇 恭喜 \(currentPlayer.name) 贏得這場比賽！"
        } else {
            nextTurn()
        }
    }
    
    // 切換到下一個人
    private func nextTurn() {
        currentTurnIndex = (currentTurnIndex + 1) % manager.activePlayers.count
    }
    
    // 🤖 電腦 AI 思考邏輯
    private func triggerBotAI() {
        // 延遲一秒鐘，模擬電腦在思考，畫面才不會快到看不懂
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // 再次防呆確保現在還是電腦的回合
            guard currentPlayer.isBot, gameOverMessage == nil else { return }
            
            // 核心 AI 策略：滿 20 分就 Hold，不然就繼續擲
            if currentTurnScore >= 20 {
                holdScore()
            } else {
                rollDice()
            }
        }
    }
    
    // 骰子點數對應圖示
    private func diceIcon(for value: Int) -> String {
        let icons = ["", "⚀", "⚁", "⚂", "⚃", "⚄", "⚅"]
        return icons[value]
    }
}

#Preview {
    ContentView()
}
