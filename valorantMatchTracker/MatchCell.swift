import UIKit

final class MatchCell: UITableViewCell {
    private let names = [UILabel(), UILabel()]
    private let scores = [UILabel(), UILabel()]
    private let information = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 3
        for (name, score) in zip(names, scores) {
            name.numberOfLines = 0
            name.adjustsFontForContentSizeCategory = true
            score.adjustsFontForContentSizeCategory = true
            score.setContentHuggingPriority(.required, for: .horizontal)
            score.setContentCompressionResistancePriority(.required, for: .horizontal)
            let row = UIStackView(arrangedSubviews: [name, score])
            row.alignment = .firstBaseline
            row.spacing = 8
            content.addArrangedSubview(row)
        }
        information.font = .preferredFont(forTextStyle: .footnote)
        information.adjustsFontForContentSizeCategory = true
        information.textColor = .secondaryLabel
        information.numberOfLines = 0
        content.addArrangedSubview(information)
        contentView.addSubview(content)
        content.translatesAutoresizingMaskIntoConstraints = false
        let margins = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            content.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            content.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
        backgroundColor = .secondarySystemGroupedBackground
        isAccessibilityElement = true
    }

    required init?(coder: NSCoder) { fatalError("MatchCell is registered by class") }

    func configure(match: ValorantMatch, subtitle: String) {
        let points = match.teams.prefix(2).map { Int($0.score ?? "") }
        var spoken = [String]()
        for i in names.indices {
            let team = i < match.teams.count ? match.teams[i] : nil
            let won = points.count == 2 && (points[i] ?? -1) > (points[1 - i] ?? Int.max)
            let font = UIFont.systemFont(ofSize: 17, weight: won ? .semibold : .regular)
            names[i].font = UIFontMetrics(forTextStyle: .body).scaledFont(for: font)
            scores[i].font = names[i].font
            let name = team?.name ?? "TBD"
            let score = team?.score ?? "–"
            names[i].text = [Self.flag(team?.country), name].filter { !$0.isEmpty }.joined(separator: "  ")
            scores[i].text = score
            spoken.append("\(name) \(score)")
        }
        information.text = subtitle
        let hasMaps = match.maps?.isEmpty == false
        accessoryType = hasMaps ? .disclosureIndicator : .none
        selectionStyle = hasMaps ? .default : .none
        accessibilityTraits = hasMaps ? .button : .staticText
        accessibilityHint = hasMaps ? "Shows map scores" : nil
        accessibilityLabel = (spoken + [subtitle]).joined(separator: ", ")
    }

    private static func flag(_ country: String?) -> String {
        let code = (country ?? "").uppercased()
        guard code.count == 2, code != "UN", code.utf8.allSatisfy({ (65...90).contains($0) }) else { return "" }
        return code.unicodeScalars.compactMap { UnicodeScalar(127397 + $0.value).map(String.init) }.joined()
    }
}
