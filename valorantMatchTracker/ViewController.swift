import UIKit

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var weekTitleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var matchesTableView: UITableView!

    let matchController = MatchController()
    var currentWeekOffset = 0
    var dayTitles: [String] = []
    var matchesByDay: [[ValorantMatch]] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        matchesTableView.dataSource = self
        matchesTableView.delegate = self
        matchesTableView.backgroundColor = UIColor(red: 0.92, green: 0.91, blue: 0.89, alpha: 1.0)
        matchesTableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        loadMatches()
    }

    func loadMatches() {
        weekTitleLabel.text = "Loading..."
        subtitleLabel.text = "Loading VCT Americas matches..."

        matchController.fetchAmericasMatches(weekOffset: currentWeekOffset) { matches, weekTitle, subtitle, emptyMessage in
            DispatchQueue.main.async {
                self.subtitleLabel.text = subtitle
                self.weekTitleLabel.text = weekTitle
                self.groupMatches(matches)
                self.showEmptyMessageIfNeeded(matches, emptyMessage: emptyMessage)
                self.matchesTableView.reloadData()
            }
        }
    }

    func groupMatches(_ matches: [ValorantMatch]) {
        let sortedMatches = matches.sorted { firstMatch, secondMatch in
            let firstDate = matchController.dateFromMatch(firstMatch) ?? Date.distantPast
            let secondDate = matchController.dateFromMatch(secondMatch) ?? Date.distantPast
            return firstDate < secondDate
        }

        let groupedMatches = Dictionary(grouping: sortedMatches) { match in
            dayStringFromMatch(match)
        }

        let sortedDays = groupedMatches.keys.sorted { firstDay, secondDay in
            let firstDate = groupedMatches[firstDay].flatMap { dayMatches in
                dayMatches.compactMap { matchController.dateFromMatch($0) }.min()
            } ?? Date.distantPast

            let secondDate = groupedMatches[secondDay].flatMap { dayMatches in
                dayMatches.compactMap { matchController.dateFromMatch($0) }.min()
            } ?? Date.distantPast

            return firstDate < secondDate
        }

        dayTitles = sortedDays
        matchesByDay = sortedDays.map { day in
            let dayMatches = groupedMatches[day] ?? []

            let sortedDayMatches = dayMatches.sorted { firstMatch, secondMatch in
                let firstDate = matchController.dateFromMatch(firstMatch) ?? Date.distantPast
                let secondDate = matchController.dateFromMatch(secondMatch) ?? Date.distantPast
                return firstDate < secondDate
            }

            return Array(sortedDayMatches.prefix(2))
        }
    }

    func showEmptyMessageIfNeeded(_ matches: [ValorantMatch], emptyMessage: String?) {
        if matches.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = emptyMessage ?? "No scheduled matches were returned by the API."
            emptyLabel.textAlignment = .center
            emptyLabel.textColor = .darkGray
            emptyLabel.numberOfLines = 0
            matchesTableView.backgroundView = emptyLabel
        } else {
            matchesTableView.backgroundView = nil
        }
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        return dayTitles.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return matchesByDay[section].count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return dayTitles[section]
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 104
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let reuseIdentifier = "MatchCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: reuseIdentifier) ?? UITableViewCell(style: .subtitle, reuseIdentifier: reuseIdentifier)

        let match = matchesByDay[indexPath.section][indexPath.row]

        cell.backgroundColor = .white
        cell.selectionStyle = .none
        cell.textLabel?.numberOfLines = 0
        cell.detailTextLabel?.numberOfLines = 0
        cell.textLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        cell.detailTextLabel?.font = UIFont.systemFont(ofSize: 14)
        cell.detailTextLabel?.textColor = .darkGray

        let firstTeam = "\(flagEmoji(code: match.teams.first?.country ?? "")) \(match.teams.first?.name ?? "TBD")"
        let secondTeam = "\(flagEmoji(code: match.teams.last?.country ?? "")) \(match.teams.last?.name ?? "TBD")"

        if match.status == "Completed" {
            cell.textLabel?.text = "\(firstTeam) \(match.teams.first?.score ?? "-")\n\(secondTeam) \(match.teams.last?.score ?? "-")"
        } else {
            cell.textLabel?.text = "\(firstTeam)\n\(secondTeam)"
        }

        cell.detailTextLabel?.text = "\(timeStringFromMatch(match, matchIndex: indexPath.row))\n\(statusTextFromMatch(match))\n\(weekTextFromEvent(match.event))"

        return cell
    }

    func dayStringFromMatch(_ match: ValorantMatch) -> String {
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "EEE, MMM d, yyyy"
        outputFormatter.locale = Locale(identifier: "en_US_POSIX")

        if let date = matchController.dateFromMatch(match) {
            return outputFormatter.string(from: date).uppercased()
        }

        return "MATCHES"
    }

    func timeStringFromMatch(_ match: ValorantMatch, matchIndex: Int) -> String {
        if let utc = match.utc {
            let formatter = ISO8601DateFormatter()

            if let date = formatter.date(from: utc) {
                var calendar = Calendar(identifier: .gregorian)
                calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
                let hour = calendar.component(.hour, from: date)

                if hour == 17 {
                    return "2:00 PM"
                }

                if hour == 20 {
                    return "5:00 PM"
                }
            }
        }

        if matchIndex % 2 == 0 {
            return "2:00 PM"
        }

        return "5:00 PM"
    }

    func statusTextFromMatch(_ match: ValorantMatch) -> String {
        if match.status == "Completed" {
            return "Completed  \(match.ago ?? "")"
        }

        return "\(match.status)  \(match.inValue ?? "")"
    }

    func weekTextFromEvent(_ event: String) -> String {
        let parts = event.components(separatedBy: "–")

        if parts.count == 2 {
            return "\(parts[1]) - \(parts[0])"
        }

        return event
    }

    func headerTitleFromMatches(_ matches: [ValorantMatch]) -> String {
        if let firstMatch = matches.first {
            let parts = firstMatch.event.components(separatedBy: "–")

            if parts.count == 2 {
                return parts[1]
            }
        }

        return "VCT Americas Matches"
    }

    func flagEmoji(code: String) -> String {
        let uppercased = code.uppercased()

        if uppercased.count != 2 || uppercased == "UN" {
            return ""
        }

        var flag = ""

        for value in uppercased.unicodeScalars {
            if let scalar = UnicodeScalar(127397 + value.value) {
                flag.unicodeScalars.append(scalar)
            }
        }

        return flag
    }

    @IBAction func goToLastWeek(_ sender: Any) {
        currentWeekOffset -= 1
        loadMatches()
    }

    @IBAction func goToNextWeek(_ sender: Any) {
        currentWeekOffset += 1
        loadMatches()
    }
}
