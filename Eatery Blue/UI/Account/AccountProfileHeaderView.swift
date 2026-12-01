//
//  AccountProfileHeaderView.swift
//  Eatery Blue
//
//  Created by Amy Yang on 11/18/26.
//

import UIKit

class AccountProfileHeaderView: UIView {
    private let refreshBleedView = UIView()
    private let titleBackgroundView = UIView()
    private let screenTitleLabel = UILabel()
    private let cardView = UIView()

    private let avatarContainer = ContainerView(pillContent: UIImageView())
    let nameLabel = UILabel()
    let emailLabel = UILabel()
    let showBarcodeButton = ButtonView(content: UIView())
    private let barcodeContainer = UIView()
    private let barcodeIconView = UIImageView()
    private let barcodeTitleLabel = UILabel()
    private let barcodeLoadingSpinner = UIActivityIndicatorView(style: .medium)
    private let profileLoadingSpinner = UIActivityIndicatorView(style: .medium)

    private static let avatarDiameter = 70
    private static let refreshBleedHeight: CGFloat = 500

    /// Distance to scroll before the compact nav "Account" title should appear.
    var screenTitleCollapseOffset: CGFloat {
        titleBackgroundView.frame.maxY
    }

    override init(frame: CGRect) {
        super.init(frame: frame)

        setUpSelf()
        setUpConstraints()
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setUpSelf() {
        layoutMargins = .zero
        clipsToBounds = false
        backgroundColor = UIColor.Eatery.default00

        addSubview(refreshBleedView)
        refreshBleedView.backgroundColor = UIColor.Eatery.blue

        addSubview(titleBackgroundView)
        titleBackgroundView.backgroundColor = UIColor.Eatery.blue

        addSubview(screenTitleLabel)
        screenTitleLabel.text = "Account"
        screenTitleLabel.font = .eateryNavigationBarLargeTitleFont
        screenTitleLabel.textColor = UIColor.Eatery.default00

        addSubview(cardView)
        cardView.backgroundColor = UIColor.Eatery.blue
        cardView.layer.cornerRadius = 8
        cardView.layoutMargins = UIEdgeInsets(top: 16, left: 15, bottom: 16, right: 15)
        setUpAvatar()
        setUpNameLabel()
        setUpEmailLabel()
        setUpProfileLoadingSpinner()
        setUpBarcodeButton()
    }

    private func setUpAvatar() {
        avatarContainer.backgroundColor = UIColor.Eatery.default00.withAlphaComponent(0.25)
        avatarContainer.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        avatarContainer.content.image = UIImage(systemName: "person.fill")
        avatarContainer.content.tintColor = UIColor.Eatery.default00
        avatarContainer.content.contentMode = .scaleAspectFit

        cardView.addSubview(avatarContainer)
    }

    private func setUpNameLabel() {
        nameLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        nameLabel.textColor = UIColor.Eatery.default00
        nameLabel.text = "Cornell Student" // placeholder
        cardView.addSubview(nameLabel)
    }

    private func setUpEmailLabel() {
        emailLabel.font = .systemFont(ofSize: 14, weight: .medium)
        emailLabel.textColor = UIColor.Eatery.default00
        emailLabel.text = "netid@cornell.edu" // placeholder
        cardView.addSubview(emailLabel)
    }

    private func setUpProfileLoadingSpinner() {
        profileLoadingSpinner.color = UIColor.Eatery.default00
        profileLoadingSpinner.hidesWhenStopped = true
        cardView.addSubview(profileLoadingSpinner)
    }

    private func setUpBarcodeButton() {
        showBarcodeButton.cornerRadius = 8
        showBarcodeButton.cornerRadiusView.backgroundColor = UIColor.Eatery.default00
        showBarcodeButton.layoutMargins = UIEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)

        let content = showBarcodeButton.content
        content.addSubview(barcodeContainer)
        barcodeContainer.addSubview(barcodeIconView)
        barcodeContainer.addSubview(barcodeTitleLabel)

        barcodeIconView.image = UIImage(systemName: "barcode.viewfinder")
        barcodeIconView.tintColor = UIColor.Eatery.primaryText
        barcodeIconView.contentMode = .scaleAspectFit

        barcodeTitleLabel.font = .preferredFont(for: .body, weight: .semibold)
        barcodeTitleLabel.textColor = UIColor.Eatery.primaryText
        barcodeTitleLabel.text = "Barcode"

        barcodeLoadingSpinner.color = UIColor.Eatery.primaryText
        barcodeLoadingSpinner.hidesWhenStopped = true
        content.addSubview(barcodeLoadingSpinner)

        barcodeContainer.snp.makeConstraints { make in
            make.centerX.top.bottom.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview()
            make.trailing.lessThanOrEqualToSuperview()
        }

        barcodeIconView.snp.makeConstraints { make in
            make.leading.centerY.equalToSuperview()
            make.top.greaterThanOrEqualToSuperview()
            make.width.height.equalTo(17)
        }

        barcodeTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(barcodeIconView.snp.trailing).offset(8)
            make.top.trailing.bottom.equalToSuperview()
        }

        barcodeLoadingSpinner.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

        cardView.addSubview(showBarcodeButton)
    }

    private func setUpConstraints() {
        refreshBleedView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(snp.top)
            make.height.equalTo(Self.refreshBleedHeight)
        }

        screenTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(16)
            make.height.equalTo(41)
        }

        titleBackgroundView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalTo(screenTitleLabel.snp.bottom).offset(7)
        }

        cardView.snp.makeConstraints { make in
            make.top.equalTo(titleBackgroundView.snp.bottom).offset(24)
            make.leading.trailing.bottom.equalToSuperview().inset(24)
        }

        avatarContainer.snp.makeConstraints { make in
            make.top.leading.equalTo(cardView.layoutMarginsGuide)
            make.width.height.equalTo(Self.avatarDiameter)
        }

        nameLabel.snp.makeConstraints { make in
            make.centerY.equalTo(avatarContainer).offset(-9)
            make.leading.equalTo(avatarContainer.snp.trailing).offset(12)
            make.trailing.lessThanOrEqualTo(cardView.layoutMarginsGuide)
        }

        emailLabel.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(2)
            make.leading.equalTo(nameLabel)
            make.trailing.lessThanOrEqualTo(cardView.layoutMarginsGuide)
        }

        profileLoadingSpinner.snp.makeConstraints { make in
            make.centerX.equalTo(cardView)
            make.centerY.equalTo(avatarContainer)
        }

        showBarcodeButton.snp.makeConstraints { make in
            make.top.equalTo(avatarContainer.snp.bottom).offset(19)
            make.leading.trailing.bottom.equalTo(cardView.layoutMarginsGuide)
        }
    }

    func updateProfile(name: String?, email: String?, image: UIImage?) {
        nameLabel.text = name ?? "Cornell Student"
        emailLabel.text = email ?? "netid@cornell.edu"

        if let image {
            avatarContainer.backgroundColor = .clear
            avatarContainer.layoutMargins = .zero
            avatarContainer.content.contentMode = .scaleAspectFill
            avatarContainer.content.image = image
        } else {
            avatarContainer.backgroundColor = UIColor.Eatery.default00.withAlphaComponent(0.25)
            avatarContainer.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
            avatarContainer.content.contentMode = .scaleAspectFit
            avatarContainer.content.image = UIImage(systemName: "person.fill")
        }
    }

    func setProfileContentHidden(_ isHidden: Bool) {
        nameLabel.isHidden = isHidden
        emailLabel.isHidden = isHidden
        avatarContainer.isHidden = isHidden
    }

    func setProfileSpinnerVisible(_ isVisible: Bool) {
        isVisible ? profileLoadingSpinner.startAnimating() : profileLoadingSpinner.stopAnimating()
    }

    func setBarcodeButtonLoading(_ isLoading: Bool) {
        showBarcodeButton.isUserInteractionEnabled = !isLoading
        barcodeContainer.isHidden = isLoading
        isLoading ? barcodeLoadingSpinner.startAnimating() : barcodeLoadingSpinner.stopAnimating()
    }
}
