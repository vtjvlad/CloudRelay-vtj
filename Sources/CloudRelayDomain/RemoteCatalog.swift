import Foundation

public protocol RemoteCatalogAdapter {
    func listRemotes() async throws -> [String]
}

public struct RemoteCatalog {
    private let adapter: any RemoteCatalogAdapter

    public init(adapter: any RemoteCatalogAdapter) {
        self.adapter = adapter
    }

    public func list() async throws -> [String] {
        try await adapter.listRemotes()
    }
}

public struct SampleRemoteCatalog: RemoteCatalogAdapter {
    public init() {}

    public func listRemotes() async throws -> [String] {
        ["archive:", "workspace:"]
    }
}

public struct RemoteCatalogSnapshot: Encodable {
    public let schemaVersion = 1
    public let remotes: [String]

    public init(remotes: [String]) {
        self.remotes = remotes
    }
}
