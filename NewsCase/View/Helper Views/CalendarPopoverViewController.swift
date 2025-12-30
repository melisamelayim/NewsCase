//
//  CalendarPopoverViewController.swift
//  NewsCase
//
//  Created by Missy on 24.12.2025.
//

import UIKit

final class CalendarPopupViewController: UIViewController {
    
    // MARK: - Properties
    var onDateSelected: ((Date) -> Void)?
    private let initialDate: Date?
    
    // MARK: - Init
    init(selectedDate: Date?) {
        self.initialDate = selectedDate
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        if let date = initialDate {
            datePicker.date = date
        }
    }
    
    // MARK: - UI Elements
    private lazy var datePicker: UIDatePicker = {
        let picker = UIDatePicker()
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .inline
        picker.tintColor = .label
        
        if let oneMonthAgo = Calendar.current.date(byAdding: .month, value: -1, to: Date()) {
            picker.minimumDate = oneMonthAgo
        }
        picker.maximumDate = Date()
        picker.translatesAutoresizingMaskIntoConstraints = false
        picker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        return picker
    }()
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(datePicker)
        
        preferredContentSize = CGSize(width: 320, height: 320)
        
        NSLayoutConstraint.activate([
            datePicker.topAnchor.constraint(equalTo: view.topAnchor),
            datePicker.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            datePicker.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            datePicker.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // MARK: - Actions
    @objc private func dateChanged() {
        onDateSelected?(datePicker.date)
        dismiss(animated: true)
    }
}
