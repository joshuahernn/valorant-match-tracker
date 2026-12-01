import Foundation

nonisolated struct EventResponse: Decodable {
    let data: [ValorantEvent]
}

nonisolated struct ValorantEvent: Decodable {
    let name: String
}

nonisolated struct MatchResponse: Decodable {
    let data: [ValorantMatch]
}

nonisolated struct ValorantMatch: Decodable {
    let id: String?
    let teams: [ValorantTeam]
    let status: String
    let event: String
    let tournament: String
    let utc: String?
    let timestamp: Int?
    let inValue: String?
    let ago: String?

    enum CodingKeys: String, CodingKey {
        case id
        case teams
        case status
        case event
        case tournament
        case utc
        case timestamp
        case inValue = "in"
        case ago
    }
}

nonisolated struct ValorantTeam: Decodable {
    let name: String
    let country: String?
    let score: String?
}
