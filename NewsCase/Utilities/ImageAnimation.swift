//
//  ImageAnimation.swift
//  NewsCase
//
//  Created by Missy on 24.12.2025.
//

import UIKit

// MARK: - Protocol
protocol ImageAnimationProtocol {
    var zoomImageView: UIImageView? { get }
}

// MARK: - Class
final class ImageAnimation: NSObject {
    
    private let operation: UINavigationController.Operation
    private let animationDuration: TimeInterval = 0.5
    
    init(operation: UINavigationController.Operation) {
        self.operation = operation
        super.init()
    }
}

// MARK: - Transitioning
extension ImageAnimation: UIViewControllerAnimatedTransitioning {
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return animationDuration
    }
    
    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard let fromVC = transitionContext.viewController(forKey: .from),
              let toVC = transitionContext.viewController(forKey: .to) else {
            transitionContext.completeTransition(false)
            return
        }
        
        let fromProtocol = (fromVC as? UINavigationController)?.topViewController as? ImageAnimationProtocol ?? fromVC as? ImageAnimationProtocol
        let toProtocol = (toVC as? UINavigationController)?.topViewController as? ImageAnimationProtocol ?? toVC as? ImageAnimationProtocol
        
        guard let sourceImageView = fromProtocol?.zoomImageView,
              let destinationImageView = toProtocol?.zoomImageView else {
            transitionContext.completeTransition(false)
            return
        }
        
        let containerView = transitionContext.containerView
        
        containerView.addSubview(toVC.view)
        toVC.view.alpha = 0
        toVC.view.layoutIfNeeded()
        
        let sourceFrame = sourceImageView.convert(sourceImageView.bounds, to: containerView)
        let destinationFrame = destinationImageView.convert(destinationImageView.bounds, to: containerView)
        
        guard let snapshotView = sourceImageView.snapshotView(afterScreenUpdates: false) else {
            transitionContext.completeTransition(false)
            return
        }
        snapshotView.frame = sourceFrame
        snapshotView.contentMode = .scaleAspectFill
        snapshotView.layer.cornerRadius = sourceImageView.layer.cornerRadius
        snapshotView.clipsToBounds = true
        
        containerView.addSubview(snapshotView)
        
        sourceImageView.isHidden = true
        destinationImageView.isHidden = true
        
        UIView.animate(withDuration: animationDuration, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0, options: [], animations: {
            toVC.view.alpha = 1
            snapshotView.frame = destinationFrame
            snapshotView.layer.cornerRadius = destinationImageView.layer.cornerRadius
        }) { _ in
            sourceImageView.isHidden = false
            destinationImageView.isHidden = false
            snapshotView.removeFromSuperview()
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
    }
}
