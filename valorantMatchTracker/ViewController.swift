import UIKit

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    @IBOutlet private weak var weekTitleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var matchesTableView: UITableView!
    @IBOutlet private weak var previousButton: UIButton!
    @IBOutlet private weak var nextButton: UIButton!

    private let matchController = MatchController()
    private var currentWeekOffset = 0
    private var requestGeneration = 0
    private var dayTitles = [String]()
    private var matchesByDay = [[ValorantMatch]]()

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
        for button in [previousButton, nextButton].compactMap({ $0 }) {
            var config = UIButton.Configuration.gray()
            config.title = button.title(for: .normal)
            config.cornerStyle = .medium
            config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 4, bottom: 12, trailing: 4)
            button.configuration = config
        }
        loadMatches()
    }

    private func loadMatches() {
        requestGeneration += 1
        let generation = requestGeneration
        previousButton.isEnabled = false
        nextButton.isEnabled = false
        display([], title: "Loading…", subtitle: "Fetching VCT Americas results", empty: "")
        matchController.fetchAmericasMatches(weekOffset: currentWeekOffset) { [weak self] matches, title, subtitle, empty in
            DispatchQueue.main.async { [weak self] in
                guard let self, self.requestGeneration == generation else { return }
                self.previousButton.isEnabled = title != "Week 1"
                self.nextButton.isEnabled = true
                let event = matches.first?.tournament ?? subtitle
                self.display(matches, title: title, subtitle: event, empty: empty ?? "No completed matches.")
            }
        }
    }

    private func display(_ matches: [ValorantMatch], title: String, subtitle: String, empty: String) {
        weekTitleLabel.text = title
        subtitleLabel.text = subtitle
        let dateLabel = DateFormatter()
        dateLabel.locale = Locale(identifier: "en_US_POSIX")
        dateLabel.timeZone = .current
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
        if let utc = match.utc, let date = ISO8601DateFormatter().date(from: utc) {
            let time = DateFormatter()
            time.locale = Locale(identifier: "en_US_POSIX")
            time.timeZone = .current
            time.dateFormat = "h:mm a z"
            context.append(time.string(from: date))
        } else {
            if let ago = match.ago { context.append(ago + " ago") }
            context.append(match.event)
        }
        cell.configure(match: match, subtitle: context.joined(separator: " · "))
        return cell
    }

    @IBAction private func goToLastWeek(_ sender: UIButton) {
        currentWeekOffset -= 1
        loadMatches()
    }

    @IBAction private func goToNextWeek(_ sender: UIButton) {
        currentWeekOffset += 1
        loadMatches()
    }
}
