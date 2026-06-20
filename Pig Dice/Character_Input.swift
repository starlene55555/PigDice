//
//  Character_Input.swift
//  Pig Dice
//
//  Created by Crystal Tang on 2026/5/20.
//

import SwiftUI

struct GamePrepView: View {
    @ObservedObject var manager: GameManager // 💡 接收外層傳進來的經理
    @Binding var currentScreen: Int          // 💡 改綁定數字
    
    @State private var playerNames = ["", "", "", ""]
    @State private var isParticipating = [true, true, false, false]
    
    // 控制「過往玩家列表」頁面顯示
    @State private var showHistorySheet = false
    @State private var currentSelectingIndex = 0
    
    @State private var isSettingBot = false
    
    let columns = [
        GridItem(.flexible(), spacing: 15),
        GridItem(.flexible(), spacing: 15)
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            Text("玩家準備大廳")
                .font(.largeTitle)
                .bold()
                .padding(.top)
            
            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(0..<4, id: \.self) { index in
                    quadrantView(for: index)
                }
            }
            .padding(.horizontal)
            
            Spacer()
            
            Button(action: { startTheGame() }) {
                Text("開始遊戲")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(readyToStart ? Color.green : Color.gray)
                    .clipShape(Capsule())
            }
            .disabled(!readyToStart)
            .padding()
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        // 💡 點擊空白處收起鍵盤與查重
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            checkDuplicateNames()
        }
        // 💡 彈出獨立的歷史紀錄清單頁面（並將當前大廳名字傳進去過濾）
        .sheet(isPresented: $showHistorySheet) {
            PlayerHistoryListView(manager: manager, occupiedNames: playerNames) { selectedName in
                playerNames[currentSelectingIndex] = selectedName
                checkDuplicateNames()
            }
        }
    }
    
    private var readyToStart: Bool {
        let count = isParticipating.filter { $0 == true }.count
        return count >= 2
    }
    
    @ViewBuilder
    private func quadrantView(for index: Int) -> some View {
        ZStack(alignment: .topLeading) {
            
            VStack(spacing: 12) {
                
                if isParticipating[index] {
                    // 第一行：ID 輸入框
                    TextField("輸入 ID", text: $playerNames[index])
                        .textFieldStyle(.roundedBorder)
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled(true)
                        .submitLabel(.done)
                        .onSubmit {
                            checkDuplicateNames()
                        }
                        .onChange(of: playerNames[index]) { newValue in
                            if isSettingBot { return }
                            
                            let filtered = newValue.filter { $0.isLetter || $0.isNumber }
                            var uppercaseResult = filtered.replacingOccurrences(of: " ", with: "").uppercased()
                            
                            // 限制最大長度為 12 個英數字
                            if uppercaseResult.count > 12 {
                                uppercaseResult = String(uppercaseResult.prefix(12))
                            }
                            
                            // 玩家手打輸入 COMPUTER 時，自動幫他改成 PLAYER
                            if uppercaseResult == "COMPUTER" {
                                playerNames[index] = "PLAYER"
                            } else {
                                if playerNames[index] != uppercaseResult {
                                    playerNames[index] = uppercaseResult
                                }
                            }
                        }
                    
                    // 第二行：選取過往玩家
                    Button(action: {
                        currentSelectingIndex = index
                        showHistorySheet = true // 開啟新頁面
                    }) {
                        Label("選取過往玩家", systemImage: "person.crop.circle.badge.plus")
                            .font(.footnote)
                    }
                    .buttonStyle(.bordered)
                    
                    // 第三行：電腦玩家
                    if index != 0 {
                        Button(action: {
                            isSettingBot = true
                            playerNames[index] = "COMPUTER"
                            
                            DispatchQueue.main.async {
                                isSettingBot = false
                                checkDuplicateNames() // 觸發查重（內部會放行 COMPUTER）
                            }
                        }) {
                            Label("電腦玩家", systemImage: "cpu")
                                .font(.footnote)
                        }
                        .buttonStyle(.bordered)
                        .tint(.purple)
                        
                    } else {
                        Spacer().frame(height: 30)
                    }
                    
                } else {
                    VStack {
                        Spacer()
                        Button("➕ 點擊加入") {
                            withAnimation { isParticipating[index] = true }
                        }
                        .font(.footnote)
                        .buttonStyle(.borderedProminent)
                        Spacer()
                    }
                    .frame(width: 150, height: 160)
                }
            }
            .padding()
            .frame(height: 240)
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(12)
            
            if index >= 2 && isParticipating[index] {
                Button(action: {
                    
                    isParticipating[index] = false
                    playerNames[index] = "" // 清空名字
                    checkDuplicateNames() // 有人退出，重新整理遞補數字
                    
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                        .font(.title)
                        .padding([.top, .leading], 10)
                        .offset(x:-20, y:-20)
                }
            }
        }
    }
    
    // 💡 核心更新：在大廳即時掃描並更正重複 ID（對 COMPUTER 特殊放行）
    private func checkDuplicateNames() {
        var nameCounts: [String: Int] = [:]
        
        for index in 0..<4 {
            if isParticipating[index] && !playerNames[index].isEmpty {
                let currentName = playerNames[index]
                
                // 💡 調整：如果是官方電腦 COMPUTER，直接跳過查重，永遠不加數字
                if currentName == "COMPUTER" {
                    continue
                }
                
                // 基礎真人的查重還原邏輯
                var baseName = currentName
                if currentName.count > 1, let lastChar = currentName.last, lastChar.isNumber {
                    let potentialBaseName = String(currentName.dropLast())
                    if playerNames.contains(potentialBaseName) {
                        baseName = potentialBaseName
                    }
                }
                
                if let count = nameCounts[baseName] {
                    let newCount = count + 1
                    nameCounts[baseName] = newCount
                    playerNames[index] = "\(baseName)\(newCount)"
                } else {
                    nameCounts[baseName] = 1
                    playerNames[index] = baseName
                }
            }
        }
    }
    
    private func startTheGame() {
        // 1. 先清空上一次對戰的名單
        manager.clearActivePlayers()
        
        // 2. 跑迴圈把這次大廳勾選參與的玩家加入進去
        for index in 0..<4 {
            if isParticipating[index] {
                // 如果格子空著，給予預設名字
                let finalName = playerNames[index].isEmpty ? "PLAYER\(index + 1)" : playerNames[index]
                
                // 只要名字開頭是 COMPUTER 就是電腦（例如 COMPUTER）
                let isBotUser = finalName.hasPrefix("COMPUTER")
                
                // 向 manager 註冊此玩家
                manager.setupPlayer(name: finalName, isBot: isBotUser)
            }
        } // <-- 這是 for 迴圈的結束
        
        // 3. 所有玩家打包完成後，優雅地轉場到階段 2 (遊戲畫面)
        withAnimation {
            currentScreen = 2
        }
    }
}
   

#Preview {
    ContentView()
}
