import SwiftUI
import Foundation
import Combine

struct Player: Codable, Identifiable, Equatable {
    // 💡 邏輯 4：將空格濾掉、英文字母全部轉大寫，確保「Alex 1」和「alex1」或「ALEX 1」完全一致
    var id: String {
        name.replacingOccurrences(of: " ", with: "").uppercased()
    }
    let name: String
    var wins: Int = 0
    var losses: Int = 0
    var isBot: Bool = false
}

class GameManager: ObservableObject {
    @Published var players: [String: Player] = [:] // 歷史紀錄
    @Published var activePlayers: [Player] = []   // 當局玩家

    init() {
        loadPlayers()
    }

    func setupPlayer(name: String, isBot: Bool = false) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        // 💡 邏輯 3 & 4：不論使用者輸入什麼，如果是電腦就叫 COMPUTER。真人就處理特殊格式
        let finalName = isBot ? "COMPUTER" : trimmedName
        let key = finalName.replacingOccurrences(of: " ", with: "").uppercased()
        
        if !isBot && players[key] == nil {
            players[key] = Player(name: finalName, isBot: false)
            savePlayers()
        }
        
        if !activePlayers.contains(where: { $0.id == key }) {
            if activePlayers.count < 4 {
                if isBot {
                    // 電腦的 ID 和名字都是 COMPUTER
                    let botPlayer = Player(name: "COMPUTER", wins: 0, losses: 0, isBot: true)
                    activePlayers.append(botPlayer)
                } else {
                    if let player = players[key] {
                        activePlayers.append(player)
                    }
                }
            }
        }
    }
    
    // 💡 邏輯 2：新增刪除玩家功能
    func deletePlayer(playerKey: String) {
        players.removeValue(forKey: playerKey)
        savePlayers()
    }
    
    func clearActivePlayers() {
        activePlayers.removeAll()
    }

    func recordMatchResult(winnerName: String) {
        let winnerKey = winnerName.replacingOccurrences(of: " ", with: "").uppercased()
        for player in activePlayers {
            if !player.isBot {
                let playerKey = player.id
                if playerKey == winnerKey {
                    players[playerKey]?.wins += 1
                } else {
                    players[playerKey]?.losses += 1
                }
            }
        }
        savePlayers()
        refreshActivePlayers()
    }

    private func refreshActivePlayers() {
        for index in activePlayers.indices {
            let player = activePlayers[index]
            if !player.isBot {
                let key = player.id
                if let updatedPlayer = players[key] {
                    activePlayers[index] = updatedPlayer
                }
            }
        }
    }

    private func savePlayers() {
        if let encoded = try? JSONEncoder().encode(players) {
            UserDefaults.standard.set(encoded, forKey: "SavedPlayers")
        }
    }

    private func loadPlayers() {
        if let data = UserDefaults.standard.data(forKey: "SavedPlayers"),
           let decoded = try? JSONDecoder().decode([String: Player].self, from: data) {
            self.players = decoded
        }
    }
}
