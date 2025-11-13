//
//  UIView+Animations.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/13/25.
//

import UIKit

extension UIView {
    
    /// Animates view expansion from bottom to top with smooth spring animation
    func animateExpandFromBottom(
        targetHeight: CGFloat,
        duration: TimeInterval = AppConstants.Animation.defaultDuration,
        superview: UIView? = nil,
        completion: (() -> Void)? = nil
    ) {
        // Set initial state
        isHidden = false
        alpha = 0
        
        // Use spring animation for natural feel
        UIView.animate(
            withDuration: duration,
            delay: 0,
            usingSpringWithDamping: 1.7,
            initialSpringVelocity: 1.6,
            options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState],
            animations: {
                self.transform = .identity
                self.alpha = 1.0
                superview?.layoutIfNeeded()
            },
            completion: { finished in
                if finished {
                    completion?()
                }
            }
        )
    }
    
    /// Animates view collapse from top to bottom with smooth animation
    func animateCollapseToBottom(
        targetHeight: CGFloat,
        duration: TimeInterval = AppConstants.Animation.defaultDuration,
        superview: UIView? = nil,
        completion: (() -> Void)? = nil
    ) {
        // Use spring animation for natural collapse
        UIView.animate(
            withDuration: duration,
            delay: 0,
            usingSpringWithDamping: 1.85,
            initialSpringVelocity: 1.4,
            options: [.curveEaseIn, .allowUserInteraction, .beginFromCurrentState],
            animations: {
                self.alpha = 0.0
                superview?.layoutIfNeeded()
            },
            completion: { finished in
                if finished {
                    self.isHidden = true
                    self.transform = .identity
                    completion?()
                }
            }
        )
    }
}

