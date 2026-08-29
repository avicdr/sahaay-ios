import Foundation
import Network
import Combine

@MainActor
public final class ConnectivityMonitor: ObservableObject {
    public static let shared = ConnectivityMonitor()

    @Published public private(set) var isOnline = false
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "avi.sahaay.connectivity")

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in self?.isOnline = path.status == .satisfied }
        }
        monitor.start(queue: queue)
    }
}
