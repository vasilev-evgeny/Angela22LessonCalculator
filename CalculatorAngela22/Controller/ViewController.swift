//
//  ViewController.swift
//  CalculatorAngela22
//
//  Created by Евгений Васильев on 05.09.2025.
//

import UIKit

class ViewController: UIViewController {
    
    enum Constants {
        static let buttonCornerRadius: CGFloat = 10
        static let displayFontSize: CGFloat = 48
        static let buttonFontSize: CGFloat = 24
        static let buttonSpacing: CGFloat = 12
        static let displayHeight: CGFloat = 120
    }
    
    private var isFinishedTypingNumber: Bool = true
    private var displayvalue : Double {
        get {
            guard let number = Double(displayLabel.text!) else {
                fatalError("cannot convert display label text to a Double")
            }
            return number
        }
        
        set {
            displayLabel.text = String(newValue)
        }
    }
    
    
    private var currentNumber: String = "0"
    private var previousNumber: Double = 0
    private var operation: String?
    private var performingMath = false
    
    //MARK: - Create UI
    private let displayLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "0"
        label.textColor = .white
        label.textAlignment = .right
        label.font = UIFont.systemFont(ofSize: Constants.displayFontSize, weight: .light)
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.5
        return label
    }()
    
    private let mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = Constants.buttonSpacing
        stackView.distribution = .fillEqually
        return stackView
    }()
    
    // Кнопки
    private let clearButton = createButton(title: "C", backgroundColor: .lightGray, titleColor: .black, tag: 11)
    private let plusMinusButton = createButton(title: "±", backgroundColor: .lightGray, titleColor: .black, tag: 12)
    private let percentButton = createButton(title: "%", backgroundColor: .lightGray, titleColor: .black, tag: 13)
    private let divideButton = createButton(title: "÷", backgroundColor: .orange, titleColor: .white, tag: 14)
    
    private let sevenButton = createButton(title: "7", backgroundColor: .darkGray, titleColor: .white, tag: 7)
    private let eightButton = createButton(title: "8", backgroundColor: .darkGray, titleColor: .white, tag: 8)
    private let nineButton = createButton(title: "9", backgroundColor: .darkGray, titleColor: .white, tag: 9)
    private let multiplyButton = createButton(title: "×", backgroundColor: .orange, titleColor: .white, tag: 10)
    
    private let fourButton = createButton(title: "4", backgroundColor: .darkGray, titleColor: .white, tag: 4)
    private let fiveButton = createButton(title: "5", backgroundColor: .darkGray, titleColor: .white, tag: 5)
    private let sixButton = createButton(title: "6", backgroundColor: .darkGray, titleColor: .white, tag: 6)
    private let subtractButton = createButton(title: "-", backgroundColor: .orange, titleColor: .white, tag: 15)
    
    private let oneButton = createButton(title: "1", backgroundColor: .darkGray, titleColor: .white, tag: 1)
    private let twoButton = createButton(title: "2", backgroundColor: .darkGray, titleColor: .white, tag: 2)
    private let threeButton = createButton(title: "3", backgroundColor: .darkGray, titleColor: .white, tag: 3)
    private let addButton = createButton(title: "+", backgroundColor: .orange, titleColor: .white, tag: 16)
    
    private let zeroButton = createButton(title: "0", backgroundColor: .darkGray, titleColor: .white, tag: 0)
    private let decimalButton = createButton(title: ",", backgroundColor: .darkGray, titleColor: .white, tag: 17)
    private let equalsButton = createButton(title: "=", backgroundColor: .orange, titleColor: .white, tag: 18)
    
    
    //MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setConstraints()
        setupButtonActions()
    }
    
    private func setupViews() {
        view.backgroundColor = .black
        
        view.addSubview(displayLabel)
        view.addSubview(mainStackView)
        
        // Создаем ряды кнопок
        let firstRow = createHorizontalStackView(arrangedSubviews: [clearButton, plusMinusButton, percentButton, divideButton])
        let secondRow = createHorizontalStackView(arrangedSubviews: [sevenButton, eightButton, nineButton, multiplyButton])
        let thirdRow = createHorizontalStackView(arrangedSubviews: [fourButton, fiveButton, sixButton, subtractButton])
        let fourthRow = createHorizontalStackView(arrangedSubviews: [oneButton, twoButton, threeButton, addButton])
        
        // Особый ряд для нуля (он шире)
        let zeroRow = UIStackView()
        zeroRow.axis = .horizontal
        zeroRow.spacing = Constants.buttonSpacing
        zeroRow.distribution = .fillProportionally
        
        let spacerView = UIView()
        spacerView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        
        zeroRow.addArrangedSubview(zeroButton)
        zeroRow.addArrangedSubview(spacerView)
        zeroRow.addArrangedSubview(decimalButton)
        zeroRow.addArrangedSubview(equalsButton)
        
        zeroButton.widthAnchor.constraint(equalTo: zeroRow.widthAnchor, multiplier: 0.5, constant: -Constants.buttonSpacing * 1.5).isActive = true
        decimalButton.widthAnchor.constraint(equalTo: equalsButton.widthAnchor).isActive = true
        
        mainStackView.addArrangedSubview(firstRow)
        mainStackView.addArrangedSubview(secondRow)
        mainStackView.addArrangedSubview(thirdRow)
        mainStackView.addArrangedSubview(fourthRow)
        mainStackView.addArrangedSubview(zeroRow)
    }
    
    
    //MARK: - Setup Button Actions
    private func setupButtonActions() {
        // Назначаем действия для цифровых кнопок
        let numberButtons = [zeroButton, oneButton, twoButton, threeButton, fourButton, fiveButton, sixButton, sevenButton, eightButton, nineButton, decimalButton]
        
        for (index, button) in numberButtons.enumerated() {
            button.addTarget(self, action: #selector(numberPressed(_:)), for: .touchUpInside)
            button.tag = index // Используем tag для определения какая цифра нажата
        }
        
        // Назначаем действие для кнопки равно
        equalsButton.addTarget(self, action: #selector(equalsPressed), for: .touchUpInside)
                
        // Назначаем действия для операционных кнопок
        let operationButtons = [addButton, subtractButton, multiplyButton, divideButton, plusMinusButton, percentButton, clearButton, equalsButton]
        for button in operationButtons {
            button.addTarget(self, action: #selector(operationPressed(_:)), for: .touchUpInside)
        }
        
        // Назначаем действие для десятичной точки
        decimalButton.addTarget(self, action: #selector(decimalPressed), for: .touchUpInside)
    }

    
    //MARK: - Button Actions
    
    // Функция для цифровых кнопок
    @objc private func numberPressed(_ sender: UIButton) {
        
        if let numValue = sender.currentTitle {
            
            if isFinishedTypingNumber == true {
                displayLabel.text = numValue
                isFinishedTypingNumber = false
            } else {
                if numValue == "," {
                    let isInt = floor(displayvalue) == displayvalue
                    if !isInt {
                        return
                    }
                }
                displayLabel.text = displayLabel.text! + numValue
            }
            
        }
    }
    
    // Функция для кнопки равно
    @objc private func equalsPressed() {
        
    }
    private var calculator = CalculatorLogic()

    // Функция для операционных кнопок
    @objc private func operationPressed(_ sender: UIButton) {
        isFinishedTypingNumber = true
        
        calculator.setNumber(displayvalue)
        
        if let calcMethod = sender.currentTitle {
            if let result = calculator.calculate(symbol: calcMethod) {
                    displayvalue = result
                }
            }
    }
    
    // Функция для десятичной точки
    @objc private func decimalPressed() {
    }
   

    
    //MARK: - Helper Methods
    private static func createButton(title: String, backgroundColor: UIColor, titleColor: UIColor, tag : Int) -> UIButton {
        let button = UIButton()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.backgroundColor = backgroundColor
        button.tag = tag
        button.setTitleColor(titleColor, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: Constants.buttonFontSize, weight: .medium)
        button.layer.cornerRadius = Constants.buttonCornerRadius
        return button
    }
    
    private func createHorizontalStackView(arrangedSubviews: [UIView]) -> UIStackView {
        let stackView = UIStackView(arrangedSubviews: arrangedSubviews)
        stackView.axis = .horizontal
        stackView.spacing = Constants.buttonSpacing
        stackView.distribution = .fillEqually
        return stackView
    }
    
    //MARK: - setConstraints
    private func setConstraints() {
        NSLayoutConstraint.activate([
            // Display label
            displayLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            displayLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            displayLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            displayLabel.heightAnchor.constraint(equalToConstant: Constants.displayHeight),
            
            // Main stack view
            mainStackView.topAnchor.constraint(equalTo: displayLabel.bottomAnchor, constant: 20),
            mainStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mainStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            mainStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
        
        // Устанавливаем высоту для всех кнопок
        let allButtons = [
            clearButton, plusMinusButton, percentButton, divideButton,
            sevenButton, eightButton, nineButton, multiplyButton,
            fourButton, fiveButton, sixButton, subtractButton,
            oneButton, twoButton, threeButton, addButton,
            zeroButton, decimalButton, equalsButton
        ]
        
        allButtons.forEach { button in
            button.heightAnchor.constraint(equalTo: button.widthAnchor).isActive = true
        }
    }
}
