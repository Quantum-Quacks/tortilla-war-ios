import Foundation
import Combine

final class PhoenixSocketManager: ObservableObject {

    @Published private(set) var isConnected = false

    var onVoteUpdate: ((Int, Int) -> Void)?

    private var webSocketTask: URLSessionWebSocketTask?
    private var refCounter = 0
    private var heartbeatTimer: Timer?
    private let url: URL

    init(url: URL) {
        self.url = url
    }

    // MARK: - Public

    func connect() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { self.connect() }
            return
        }
        guard webSocketTask == nil else { return }

        let task = URLSession.shared.webSocketTask(with: url)
        webSocketTask = task
        task.resume()
        receiveMessages()
        joinChannel()
        scheduleHeartbeat()
    }

    func vote(choice: String) {
        // join_ref debe coincidir con el joinRef usado en phx_join ("1")
        sendMessage(joinRef: "1", ref: nextRef(), topic: "vote:lobby",
                    event: "vote", payload: ["choice": choice])
    }

    // MARK: - Private

    private func nextRef() -> String {
        refCounter += 1
        return "\(refCounter)"
    }

    private func sendMessage(joinRef: String?, ref: String, topic: String,
                             event: String, payload: [String: Any]) {
        // joinRef must be NSNull(), not Swift nil — JSONSerialization can't handle Optional
        let parts: [Any] = [joinRef ?? NSNull(), ref, topic, event, payload]
        guard let data = try? JSONSerialization.data(withJSONObject: parts),
              let text = String(data: data, encoding: .utf8) else { return }
        webSocketTask?.send(.string(text)) { _ in }
    }

    private func joinChannel() {
        sendMessage(joinRef: "1", ref: "1", topic: "vote:lobby", event: "phx_join", payload: [:])
    }

    private func scheduleHeartbeat() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.sendMessage(joinRef: nil, ref: self.nextRef(),
                             topic: "phoenix", event: "heartbeat", payload: [:])
        }
    }

    private func receiveMessages() {
        webSocketTask?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let message):
                if case .string(let text) = message {
                    self.handleText(text)
                }
                self.receiveMessages()

            case .failure:
                DispatchQueue.main.async {
                    self.isConnected = false
                    self.webSocketTask = nil
                    self.heartbeatTimer?.invalidate()
                    self.heartbeatTimer = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        self.connect()
                    }
                }
            }
        }
    }

    private func handleText(_ text: String) {
        guard
            let data = text.data(using: .utf8),
            // JSONSerialization devuelve [Any], NO [Any?] — el cast a [Any?] siempre falla
            let array = try? JSONSerialization.jsonObject(with: data) as? [Any],
            array.count == 5,
            let event = array[3] as? String
        else { return }

        switch event {
        case "phx_reply":
            guard let payload = array[4] as? [String: Any] else { return }
            if (payload["status"] as? String) == "ok" {
                DispatchQueue.main.async { self.isConnected = true }
            }
            if let response = payload["response"] as? [String: Any] {
                notifyVoteUpdate(response)
            }

        case "vote_updated":
            if let payload = array[4] as? [String: Any] {
                notifyVoteUpdate(payload)
            }

        default:
            break
        }
    }

    private func notifyVoteUpdate(_ payload: [String: Any]) {
        let con = payload["con_cebolla"] as? Int ?? 0
        let sin = payload["sin_cebolla"] as? Int  ?? 0
        DispatchQueue.main.async { [weak self] in
            self?.onVoteUpdate?(con, sin)
        }
    }
}
