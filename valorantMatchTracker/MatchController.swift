import Foundation

class MatchController {

    func fetchAmericasMatches(weekOffset: Int, completion: @escaping ([ValorantMatch], String, String, String?) -> Void) {
        var allMatches: [ValorantMatch] = []
        let pageNumbers = [1, 2, 3, 4, 5, 6, 7, 8]

        fetchResultsPages(pageNumbers: pageNumbers, index: 0, allMatches: allMatches) { matches in
            allMatches = matches

            let americasMatches = allMatches.filter { match in
                match.tournament.localizedCaseInsensitiveContains("VCT") &&
                match.tournament.localizedCaseInsensitiveContains("Americas") &&
                match.status == "Completed"
            }

            let weekendMatches = americasMatches.filter { match in
                guard let matchDate = self.dateFromMatch(match) else {
                    return false
                }

                let weekday = Calendar.current.component(.weekday, from: matchDate)
                return weekday == 6 || weekday == 7 || weekday == 1
            }

            let weekNumbers = weekendMatches.compactMap { match in
                self.weekNumberFromEvent(match.event)
            }

            let latestWeekNumber = weekNumbers.max() ?? 1
            let selectedWeekNumber = latestWeekNumber + weekOffset

            let weekMatches = weekendMatches.filter { match in
                self.weekNumberFromEvent(match.event) == selectedWeekNumber
            }

            let sortedMatches = weekMatches.sorted { firstMatch, secondMatch in
                let firstDate = self.dateFromMatch(firstMatch) ?? Date.distantPast
                let secondDate = self.dateFromMatch(secondMatch) ?? Date.distantPast
                return firstDate < secondDate
            }

            let title = "Week \(selectedWeekNumber)"
            var subtitle = "Showing completed matches from earlier weeks"
            var emptyMessage = "No completed VCT Americas matches were returned by the API."

            if weekOffset == 0 {
                subtitle = "Showing the latest completed VCT Americas matches"
            }

            if weekOffset > 0 {
                subtitle = "This week hasn't happened yet, stay tuned for updates!"
                emptyMessage = "This week hasn't happened yet, stay tuned for updates!"
            }

            completion(sortedMatches, title, subtitle, emptyMessage)
        }
    }

    func fetchResultsPages(pageNumbers: [Int], index: Int, allMatches: [ValorantMatch], completion: @escaping ([ValorantMatch]) -> Void) {
        if index >= pageNumbers.count {
            completion(allMatches)
            return
        }

        let page = pageNumbers[index]
        let urlString = "https://vlr.orlandomm.net/api/v1/results?page=\(page)"

        guard let url = URL(string: urlString) else {
            completion(allMatches)
            return
        }

        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            let jsonDecoder = JSONDecoder()
            var updatedMatches = allMatches

            if let data = data, let matchResponse = try? jsonDecoder.decode(MatchResponse.self, from: data) {
                updatedMatches.append(contentsOf: matchResponse.data)
            }

            self.fetchResultsPages(pageNumbers: pageNumbers, index: index + 1, allMatches: updatedMatches, completion: completion)
        }

        task.resume()
    }

    func dateFromMatch(_ match: ValorantMatch) -> Date? {
        if let utc = match.utc {
            let formatter = ISO8601DateFormatter()

            if let date = formatter.date(from: utc) {
                return date
            }
        }

        if let ago = match.ago {
            return dateFromAgo(ago)
        }

        return nil
    }

    func dateFromAgo(_ ago: String) -> Date? {
        let parts = ago.components(separatedBy: " ")
        var totalSeconds = 0

        for part in parts {
            if part.hasSuffix("d") {
                let value = Int(part.replacingOccurrences(of: "d", with: "")) ?? 0
                totalSeconds += value * 24 * 60 * 60
            } else if part.hasSuffix("h") {
                let value = Int(part.replacingOccurrences(of: "h", with: "")) ?? 0
                totalSeconds += value * 60 * 60
            } else if part.hasSuffix("m") {
                let value = Int(part.replacingOccurrences(of: "m", with: "")) ?? 0
                totalSeconds += value * 60
            }
        }

        return Date().addingTimeInterval(TimeInterval(-totalSeconds))
    }

    func weekNumberFromEvent(_ event: String) -> Int? {
        if !event.contains("Week ") {
            return nil
        }

        let parts = event.components(separatedBy: "Week ")

        if let lastPart = parts.last {
            let numberText = lastPart.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            return Int(numberText)
        }

        return nil
    }
}
