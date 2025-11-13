//
//  HoldingTableViewCell.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//

import UIKit

class HoldingTableViewCell: UITableViewCell {
    
    @IBOutlet weak var qtyLabel: UILabel!
    @IBOutlet weak var profitlossLabel: UILabel!
    @IBOutlet weak var ltpLabel: UILabel!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var stockNameLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    var cellData: Holding? {
        didSet {
            configureCell()
        }
    }
    
    // MARK: - Configuration
    private func configureCell() {
        guard let model = cellData else {
            return
        }
        
        // Calculate P&L: (LTP - AvgPrice) * Quantity
        let pnl = (model.ltp - model.avgPrice) * model.quantity
        
        // Set quantity
        qtyLabel.text = "\(Int(model.quantity))"
        
        // Format P&L with color coding using helper
        let pnlParts = pnl.signedParts()
        profitlossLabel.text = "\(pnlParts.prefix)\(pnlParts.absValue)"
        profitlossLabel.textColor = pnlParts.color
        
        // Set LTP using FormatHelper
        ltpLabel.text = "₹ \(FormatHelper.format(model.ltp))"
        
        // Set stock symbol
        stockNameLabel.text = model.symbol
    }
}
