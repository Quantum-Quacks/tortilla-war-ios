import Foundation

enum Config {
    // MARK: - Server URL
    // For Simulator:      use socketURLLocal
    // For real device:    replace "192.168.x.x" with your Mac's LAN IP
    // For production:     use socketURLProd (Fly.io)

    static let socketURLLocal = URL(string: "ws://localhost:4000/socket/websocket?vsn=2.0.0")!
    static let socketURLProd  = URL(string: "wss://tortilla-war.fly.dev/socket/websocket?vsn=2.0.0")!

    // Deployed to Fly.io (Paris). Switch to socketURLLocal for simulator dev.
    static let socketURL = socketURLProd
}
