//
//  AccountViewController.swift
//  Eatery Blue
//
//  Created by William Ma on 1/7/22.
//

import UIKit

class AccountViewController: UIViewController {
    struct TransactionItem {
        let title: String
        let time: String
        let date: String
        let amount: NSAttributedString
    }

    struct BalanceItem {
        let title: String
        let subtitle: NSAttributedString
    }

    private let refreshControl = UIRefreshControl()
    private let tableView = UITableView()

    let spinner = UIActivityIndicatorView(style: .large)
    let transactionsHeaderView = AccountTransactionsHeaderView()

    var onShowBarcode: (() -> Void)?

    private(set) var balanceItems: [BalanceItem] = []
    private(set) var transactionItems: [TransactionItem] = []

    let profileHeaderView = AccountProfileHeaderView()
    private var isProfileHeaderInstalled = false

    override func viewDidLoad() {
        super.viewDidLoad()

        setUpNavigation()
        setUpView()
        setUpConstraints()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        RootViewController.setStatusBarStyle(.lightContent)
    }

    func setUpNavigation() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.Eatery.blue
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.Eatery.default00,
            .font: UIFont.eateryNavigationBarTitleFont
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor.Eatery.default00,
            .font: UIFont.eateryNavigationBarLargeTitleFont
        ]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
        // Compact title shows after the large "Account" header scrolls away.
        navigationItem.title = ""
        navigationItem.largeTitleDisplayMode = .never

        let settingsItem = UIBarButtonItem(
            image: UIImage(named: "Settings"),
            style: .plain,
            target: self,
            action: #selector(didTapSettingsButton)
        )
        settingsItem.tintColor = UIColor.Eatery.default00
        navigationItem.rightBarButtonItem = settingsItem
        navigationController?.navigationBar.isTranslucent = false
    }

    private func setUpView() {
        view.backgroundColor = UIColor.Eatery.default00

        view.addSubview(tableView)
        setUpTableView()

        view.addSubview(spinner)
        setUpSpinnerView()
    }

    private func setUpTableView() {
        tableView.allowsSelection = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.backgroundColor = UIColor.Eatery.default00
        tableView.tableHeaderView = UIView()
        tableView.tableFooterView = UIView()
        tableView.separatorStyle = .none

        refreshControl.tintColor = UIColor.Eatery.default00
        refreshControl.addTarget(self, action: #selector(didRefresh(_:)), for: .valueChanged)
        tableView.refreshControl = refreshControl

        tableView.register(AccountBalanceTableViewCell.self, forCellReuseIdentifier: "balance")
        tableView.register(AccountTransactionTableViewCell.self, forCellReuseIdentifier: "transaction")
    }

    private func setUpSpinnerView() {
        spinner.hidesWhenStopped = true
    }

    private func setUpConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        spinner.snp.makeConstraints { make in
            make.centerX.centerY.equalToSuperview()
        }
    }

    /// Only the logged-in Account screen calls this.
    func setUpBarcodeEntry() {
        profileHeaderView.showBarcodeButton.buttonPress { [weak self] _ in
            self?.onShowBarcode?()
        }

        isProfileHeaderInstalled = true
        tableView.tableHeaderView = profileHeaderView
        layoutProfileHeader()
    }

    func updateProfile(name: String?, email: String?, image: UIImage?) {
        profileHeaderView.updateProfile(name: name, email: email, image: image)
        layoutProfileHeader()
    }

    func updateBarcodeEntry(isEnabled: Bool) {
        profileHeaderView.showBarcodeButton.isUserInteractionEnabled = isEnabled
        profileHeaderView.showBarcodeButton.alpha = isEnabled ? 1 : 0.4
    }

    func setShowBarcodeLoading(_ isLoading: Bool) {
        profileHeaderView.setBarcodeButtonLoading(isLoading)
    }

    func setProfileContentHidden(_ isHidden: Bool) {
        profileHeaderView.setProfileContentHidden(isHidden)
        layoutProfileHeader()
    }

    func setProfileSpinnerVisible(_ isVisible: Bool) {
        profileHeaderView.setProfileSpinnerVisible(isVisible)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        if isProfileHeaderInstalled {
            layoutProfileHeader()
        }
    }

    private func layoutProfileHeader() {
        let width = tableView.bounds.width > 0 ? tableView.bounds.width : view.bounds.width
        guard width > 0 else {
            return
        }

        let size = profileHeaderView.systemLayoutSizeFitting(
            CGSize(width: width, height: 0),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        let frame = CGRect(x: 0, y: 0, width: width, height: size.height)
        if profileHeaderView.frame != frame {
            profileHeaderView.frame = frame
            tableView.tableHeaderView = profileHeaderView
        }
    }

    func updateCells(balances: [BalanceItem], transactions: [TransactionItem]) {
        balanceItems = balances
        transactionItems = transactions
        tableView.reloadData()
    }

    @objc private func didTapSettingsButton() {
        let viewController = SettingsMainMenuModelController()
        navigationController?.pushViewController(viewController, animated: true)
    }

    @objc func didRefresh(_: UIRefreshControl) {}
}

extension AccountViewController: UITableViewDataSource {
    func numberOfSections(in _: UITableView) -> Int {
        2
    }

    func tableView(_: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 3 + balanceItems
            .count // First cell is a breaker, second is the header, last cell is a large separator
        case 1: return 1 + transactionItems.count // First cell is the header
        default: return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            if indexPath.row == 0 {
                let view = UIView()
                view.backgroundColor = UIColor.Eatery.gray00
                view.snp.makeConstraints { make in
                    make.height.equalTo(14)
                }
                return UITableViewCell(content: view)
            } else if indexPath.row == 1 {
                let view = ContainerView(content: UILabel())
                view.content.font = .preferredFont(for: .title2, weight: .semibold)
                view.content.text = "Meal Plan"
                view.layoutMargins = UIEdgeInsets(top: 12, left: 16, bottom: 0, right: 16)
                return UITableViewCell(content: view)
            } else if indexPath.row == balanceItems.count + 2 {
                let view = UIView()
                view.backgroundColor = UIColor.Eatery.gray00
                view.snp.makeConstraints { make in
                    make.height.equalTo(14)
                }
                return UITableViewCell(content: view)
            } else {
                let balance = balanceItems[indexPath.row - 2]
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "balance", for: indexPath)
                    as? AccountBalanceTableViewCell else { return UITableViewCell() }
                cell.titleLabel.text = balance.title
                cell.subtitleLabel.attributedText = balance.subtitle
                return cell
            }

        case 1:
            if indexPath.row == 0 {
                return UITableViewCell(content: transactionsHeaderView)

            } else {
                let transaction = transactionItems[indexPath.row - 1]
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "transaction", for: indexPath)
                    as? AccountTransactionTableViewCell else { return UITableViewCell() }

                cell.titleLabel.text = transaction.title
                cell.subtitleLabel.text = "\(transaction.time) · \(transaction.date)"
                cell.amountLabel.attributedText = transaction.amount
                return cell
            }

        default:
            return UITableViewCell()
        }
    }
}

extension AccountViewController: UITableViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard isProfileHeaderInstalled else { return }

        let scrolled = scrollView.contentOffset.y + scrollView.adjustedContentInset.top
        let showCompactTitle = scrolled > profileHeaderView.screenTitleCollapseOffset
        let title = showCompactTitle ? "Account" : ""
        if navigationItem.title != title {
            navigationItem.title = title
        }
    }
}
