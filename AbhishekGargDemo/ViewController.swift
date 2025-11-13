//
//  ViewController.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak private var tableView: UITableView!
    @IBOutlet weak private var bottomStickView: UIView!
    @IBOutlet weak private var bottomPercentageLabel: UILabel!
    @IBOutlet weak private var pricePercentageLabel: UILabel!
    @IBOutlet weak private var detailsView: UIView!
    @IBOutlet weak private var currentValueLabel: UILabel!
    @IBOutlet weak private var totalInvestmentLabel: UILabel!
    @IBOutlet weak private var todatProfileLabel: UILabel!
    @IBOutlet weak private var bottomViewArrow: UIImageView!
    @IBOutlet weak private var detailsViewSeperatorView: UIView!
    @IBOutlet weak private var bottomViewSeperatorView: UIView!
    
    private var isDetailsViewExpanded = false
    private var detailsViewHeightConstraint: NSLayoutConstraint?
    
    private lazy var viewModel: HoldingsViewModel = {
        let repo = HoldingsRepository()
        let vm = HoldingsViewModel(repository: repo)
        vm.delegate = self
        return vm
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        viewModel.fetchData()
    }
}

extension ViewController {
    
    private func configureUI() {
        detailsView.isHidden = true
        detailsView.alpha = 0
        
        updateArrowState(isExpanded: false)
        
        setupBottomStickView()
        
        tableView.dataSource = self
        tableView.register(
            UINib(nibName: String(describing: HoldingTableViewCell.self), bundle: nil),
            forCellReuseIdentifier: AppConstants.CellIdentifier.holdingCell
        )
    }
    
    private func setupBottomStickView() {
        // Add tap gesture to bottomStickView
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(bottomStickViewTapped))
        bottomStickView.addGestureRecognizer(tapGesture)
        bottomStickView.isUserInteractionEnabled = true
        
        // Setup details view constraints for animation
        setupDetailsViewConstraints()
    }
    
    private func setupDetailsViewConstraints() {
        // Find existing height constraint or create one
        if detailsViewHeightConstraint == nil {
            // Look for existing height constraint
            for constraint in detailsView.constraints {
                if constraint.firstAttribute == .height {
                    detailsViewHeightConstraint = constraint
                    break
                }
            }
            
            // If no height constraint exists, find it from superview constraints
            if detailsViewHeightConstraint == nil {
                if let superview = detailsView.superview {
                    for constraint in superview.constraints {
                        if (constraint.firstItem === detailsView && constraint.firstAttribute == .height) ||
                           (constraint.secondItem === detailsView && constraint.secondAttribute == .height) {
                            detailsViewHeightConstraint = constraint
                            break
                        }
                    }
                }
            }
            
            // If still no constraint found, create one
            if detailsViewHeightConstraint == nil {
                // Get the current frame height or use default
                let targetHeight = detailsView.frame.height > 0 ? detailsView.frame.height : AppConstants.UI.defaultDetailsViewHeight
                detailsViewHeightConstraint = detailsView.heightAnchor.constraint(equalToConstant: targetHeight)
                detailsViewHeightConstraint?.isActive = true
                // Store original height
                detailsView.tag = Int(targetHeight)
            } else {
                // Store the original height value
                let originalHeight = detailsViewHeightConstraint?.constant ?? AppConstants.UI.defaultDetailsViewHeight
                detailsView.tag = Int(originalHeight)
            }
            
            // Set initial height to 0 (collapsed)
            detailsViewHeightConstraint?.constant = 0
        }
    }
    
    @objc private func bottomStickViewTapped() {
        toggleDetailsView()
    }
    
    private func toggleDetailsView() {
        isDetailsViewExpanded.toggle()
        
        if isDetailsViewExpanded {
            expandDetailsView()
        } else {
            collapseDetailsView()
        }
    }
    
    private func expandDetailsView() {
        let targetHeight = detailsView.tag > 0 ? CGFloat(detailsView.tag) : AppConstants.UI.defaultDetailsViewHeight
        
        // Update height constraint
        detailsViewHeightConstraint?.constant = targetHeight
        
        // Animate from bottom to top using extension
        detailsView.animateExpandFromBottom(targetHeight: targetHeight) { [weak self] in
            self?.view.layoutIfNeeded()
        }
        
        // Update arrow to point down
        updateArrowState(isExpanded: true)
    }
    
    private func collapseDetailsView() {
        let targetHeight = detailsView.tag > 0 ? CGFloat(detailsView.tag) : AppConstants.UI.defaultDetailsViewHeight
        
        // Update height constraint
        detailsViewHeightConstraint?.constant = 0
        
        // Animate from top to bottom using extension
        detailsView.animateCollapseToBottom(targetHeight: targetHeight) { [weak self] in
            self?.view.layoutIfNeeded()
        }
        
        // Update arrow to point up
        updateArrowState(isExpanded: false)
    }
    
    private func updateArrowState(isExpanded: Bool) {
        bottomViewArrow.image = isExpanded ?  UIImage(named: "arrow_down") : UIImage(named: "arrow_up")
        bottomViewSeperatorView.isHidden = isExpanded
        detailsViewSeperatorView.isHidden = !isExpanded
    }
}

extension ViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.holdings.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard viewModel.holdings.count > indexPath.row else { return UITableViewCell() }
        let cellModel = viewModel.holdings[indexPath.row]
        
        if let cell = tableView.dequeueReusableCell(withIdentifier: AppConstants.CellIdentifier.holdingCell, for: indexPath) as? HoldingTableViewCell {
            cell.cellData = cellModel
            return cell
        }
        
        return UITableViewCell()
    }
}

extension ViewController: HoldingsViewModelDelegate {
    
    func didLoadHoldingsSuccessfully() {
        setBottomSheetText()
        tableView.reloadData()
    }
    
    func didFailToLoadHoldings(error: Error) {
        // Show error alert or handle error state
        showErrorAlert(error: error)
    }
    
    private func showErrorAlert(error: Error) {
        let message: String
        if let nsError = error as NSError? {
            message = nsError.localizedDescription
        } else {
            message = AppConstants.ErrorMessage.networkError
        }
        
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

private extension ViewController {
    
    func setBottomSheetText() {
        let cv = FormatHelper.format(viewModel.currentValue)
        let ti = FormatHelper.format(viewModel.totalInvestment)

        let totalParts = viewModel.totalPnL.signedParts()
        let todayParts = viewModel.todaysPnL.signedParts()

        currentValueLabel.text = "₹ \(cv)"
        totalInvestmentLabel.text = "₹ \(ti)"

        todatProfileLabel.text = "\(todayParts.prefix)\(todayParts.absValue)"
        todatProfileLabel.textColor = todayParts.color

        pricePercentageLabel.text = "\(totalParts.prefix)\(totalParts.absValue)"
        pricePercentageLabel.textColor = totalParts.color

        let perc = (viewModel.totalInvestment > 0)
            ? (viewModel.totalPnL / viewModel.totalInvestment) * 100
            : 0
        let percText = String(format: "%.2f%%", abs(perc))
        bottomPercentageLabel.text = "(\(percText))"
        bottomPercentageLabel.textColor = totalParts.color
    }
}
