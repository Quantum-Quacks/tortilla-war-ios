import Foundation
import Combine

@MainActor
final class VoteViewModel: ObservableObject {

    @Published var conCebolla: Int = 0
    @Published var sinCebolla: Int = 0
    @Published var isConnected: Bool = false
    @Published var lastVote: String? = nil

    private let socket: PhoenixSocketManager
    private var cancellables = Set<AnyCancellable>()

    var total: Int { conCebolla + sinCebolla }

    var conCebollaPct: Double {
        guard total > 0 else { return 0.5 }
        return Double(conCebolla) / Double(total)
    }

    var winnerText: String {
        if total == 0 { return "Empieza la guerra" }
        let diff = abs(conCebolla - sinCebolla)
        if conCebolla > sinCebolla {
            return diff > 20 ? "Con cebolla domina" : "Con cebolla va ganando"
        } else if sinCebolla > conCebolla {
            return diff > 20 ? "Sin cebolla domina" : "Sin cebolla va ganando"
        }
        return "Empate total"
    }

    init(socketURL: URL = Config.socketURL) {
        socket = PhoenixSocketManager(url: socketURL)

        socket.$isConnected
            .receive(on: DispatchQueue.main)
            .assign(to: \.isConnected, on: self)
            .store(in: &cancellables)

        socket.onVoteUpdate = { [weak self] con, sin in
            Task { @MainActor [weak self] in
                self?.conCebolla = con
                self?.sinCebolla = sin
            }
        }

        socket.connect()
    }

    func vote(choice: String) {
        lastVote = choice
        socket.vote(choice: choice)
        // Reset para que cada tap vuelva a disparar la animación (spam friendly)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 150_000_000)
            lastVote = nil
        }
    }
}
