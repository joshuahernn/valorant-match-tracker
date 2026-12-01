import UIKit

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var weekTitleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var matchesTableView: UITableView!
    @IBOutlet private weak var sourceButton: UIButton!
    @IBOutlet private weak var previousButton: UIButton!
    @IBOutlet private weak var nextButton: UIButton!

    private let matchController = MatchController()
    private var currentWeekOffset = 0
    private var requestGeneration = 0
    private var showingArchive = false
    private var archivedMatches = [ValorantMatch]()
    private var archiveWeeks = [Int]()
    private var archiveIndex = 0
    private var dayTitles = [String]()
    private var matchesByDay = [[ValorantMatch]]()
    private let venue = TimeZone(identifier: "America/Los_Angeles") ?? .current

    override func viewDidLoad() {
        super.viewDidLoad()
        let paper = UIColor { traits in
            traits.userInterfaceStyle == .dark ? .systemGroupedBackground : UIColor(red: 0.945, green: 0.941, blue: 0.929, alpha: 1)
        }
        view.backgroundColor = paper
        matchesTableView.backgroundColor = paper
        matchesTableView.dataSource = self
        matchesTableView.delegate = self
        matchesTableView.register(MatchCell.self, forCellReuseIdentifier: "MatchCell")
        matchesTableView.rowHeight = UITableView.automaticDimension
        matchesTableView.estimatedRowHeight = 89
        matchesTableView.layer.cornerRadius = 9
        weekTitleLabel.font = UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: .boldSystemFont(ofSize: 32))
        weekTitleLabel.adjustsFontForContentSizeCategory = true
        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.adjustsFontForContentSizeCategory = true
        subtitleLabel.textColor = .secondaryLabel
        sourceButton.setContentHuggingPriority(.required, for: .horizontal)
        sourceButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        for (button, title) in [(previousButton!, "Last Week"), (nextButton!, "Next Week")] {
            var config = UIButton.Configuration.gray()
            config.title = title
            config.cornerStyle = .medium
            config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 4, bottom: 12, trailing: 4)
            button.configuration = config
        }
        loadMatches()
    }

    private func loadMatches() {
        requestGeneration += 1
        sourceButton.setTitle(showingArchive ? "Latest results" : "View demo", for: .normal)
        if showingArchive {
            if archivedMatches.isEmpty, let url = Bundle.main.url(forResource: "Archive", withExtension: "json"),
               let data = try? Data(contentsOf: url), let matches = try? JSONDecoder().decode([ValorantMatch].self, from: data) {
                archivedMatches = matches
                archiveWeeks = Set(matches.compactMap(\.week)).sorted()
                archiveIndex = min(1, max(0, archiveWeeks.count - 1))
            }
            previousButton.isEnabled = archiveIndex > 0
            nextButton.isEnabled = archiveIndex + 1 < archiveWeeks.count
            guard archiveWeeks.indices.contains(archiveIndex) else {
                display([], title: "Archive demo", subtitle: "", empty: "The bundled archive could not be opened.")
                return
            }
            let week = archiveWeeks[archiveIndex]
            display(archivedMatches.filter { $0.week == week }, title: "Week \(week)",
                    subtitle: "Archive demo · VCT Americas 2025 Stage 1", empty: "")
            return
        }

        let generation = requestGeneration
        previousButton.isEnabled = false
        nextButton.isEnabled = false
        display([], title: "Loading…", subtitle: "Fetching VCT Americas results", empty: "")
        matchController.fetchAmericasMatches(weekOffset: currentWeekOffset) { [weak self] matches, title, subtitle, empty in
            DispatchQueue.main.async { [weak self] in
                guard let self, self.requestGeneration == generation else { return }
                self.previousButton.isEnabled = true
                self.nextButton.isEnabled = true
                self.display(matches, title: title, subtitle: subtitle, empty: empty ?? "No completed matches.")
            }
        }
    }

    private func display(_ matches: [ValorantMatch], title: String, subtitle: String, empty: String) {
        weekTitleLabel.text = title
        subtitleLabel.text = subtitle
        let dateLabel = DateFormatter()
        dateLabel.locale = Locale(identifier: "en_US_POSIX")
        dateLabel.timeZone = showingArchive ? venue : .current
        dateLabel.dateFormat = "EEE, MMM d, yyyy"
        dayTitles.removeAll()
        matchesByDay.removeAll()
        for match in matches {
            guard let date = matchController.dateFromMatch(match) else { continue }
            let day = dateLabel.string(from: date).uppercased()
            if dayTitles.last != day {
                dayTitles.append(day)
                matchesByDay.append([])
            }
            let index = matchesByDay.count - 1
            if matchesByDay[index].count < 2 { matchesByDay[index].append(match) }
        }
        let message = UILabel()
        message.text = empty
        message.textColor = .secondaryLabel
        message.textAlignment = .center
        message.numberOfLines = 0
        matchesTableView.backgroundView = matchesByDay.isEmpty ? message : nil
        matchesTableView.reloadData()
        matchesTableView.setContentOffset(CGPoint(x: 0, y: -matchesTableView.adjustedContentInset.top), animated: false)
    }

    func numberOfSections(in tableView: UITableView) -> Int { dayTitles.count }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        matchesByDay[section].count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        dayTitles[section]
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MatchCell", for: indexPath) as! MatchCell
        let match = matchesByDay[indexPath.section][indexPath.row]
        var context = [match.status]
        if showingArchive, let date = matchController.dateFromMatch(match) {
            let time = DateFormatter()
            time.locale = Locale(identifier: "en_US_POSIX")
            time.timeZone = venue
            time.dateFormat = "h:mm a"
            context.append(time.string(from: date) + " PT")
        } else {
            if let ago = match.ago { context.append(ago + " ago") }
            context.append(match.event)
        }
        cell.configure(match: match, subtitle: context.joined(separator: " · "))
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let match = matchesByDay[indexPath.section][indexPath.row]
        guard let maps = match.maps, !maps.isEmpty else { return }
        let title = match.teams.map(\.name).joined(separator: " vs. ")
        let lines = maps.map { map in "\(map.name)   " + map.scores.map(String.init).joined(separator: "–") }
        let alert = UIAlertController(title: title, message: lines.joined(separator: "\n"), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Done", style: .default))
        present(alert, animated: true)
    }

    @IBAction private func switchSource(_ sender: UIButton) {
        showingArchive.toggle()
        loadMatches()
    }

    @IBAction private func goToLastWeek(_ sender: UIButton) {
        if showingArchive { archiveIndex -= 1 } else { currentWeekOffset -= 1 }
        loadMatches()
    }

    @IBAction private func goToNextWeek(_ sender: UIButton) {
        if showingArchive { archiveIndex += 1 } else { currentWeekOffset += 1 }
        loadMatches()
    }
}
