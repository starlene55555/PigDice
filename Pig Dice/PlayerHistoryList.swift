import SwiftUI

struct PlayerHistoryListView: View {
    @ObservedObject var manager: GameManager
    // 💡 接收從大廳傳進來的「當前大廳四格名單」
    let occupiedNames: [String]
    @Environment(\.dismiss) var dismiss
    
    var onSelect: (String) -> Void
    
    @State private var selectedPlayer: Player? = nil
    @State private var showActionSheet = false
    @State private var showDeleteConfirmation = false

    // 💡 計算屬性：只撈出「名字沒有出現在大廳」的歷史玩家，杜絕重疊選取
    private var availablePlayers: [Player] {
        Array(manager.players.values).filter { player in
            !occupiedNames.contains(player.name) && !occupiedNames.contains(player.id)
        }
    }

    var body: some View {
        NavigationStack {
            // 💡 使用過濾後的資料清單
            List(availablePlayers) { player in
                HStack {
                    VStack(alignment: .leading) {
                        Text(player.name)
                            .font(.headline)
                        Text("勝: \(player.wins) / 敗: \(player.losses)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedPlayer = player
                    showActionSheet = true
                }
            }
            .navigationTitle("選擇過往玩家")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("關閉") { dismiss() }
                }
            }
            .confirmationDialog(
                selectedPlayer?.name ?? "操作",
                isPresented: $showActionSheet,
                titleVisibility: .visible
            ) {
                Button("選擇此玩家") {
                    if let player = selectedPlayer {
                        onSelect(player.name)
                        dismiss()
                    }
                }
                Button("❌ 刪除紀錄", role: .destructive) {
                    showDeleteConfirmation = true
                }
            }
            .alert("確定要刪除嗎？", isPresented: $showDeleteConfirmation, presenting: selectedPlayer) { player in
                Button("確定刪除", role: .destructive) {
                    manager.deletePlayer(playerKey: player.id)
                }
                Button("取消", role: .cancel) {}
            } message: { player in
                Text("這將會永久刪除 \(player.name) 的勝敗紀錄，且無法復原。")
            }
        }
    }
}
