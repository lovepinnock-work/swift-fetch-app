//
//  ProfileViewController.swift
//  ProfileFetchApp
//
//  Created by Love Pinnock on 1/13/26.
//
// ViewController(VC) owns presentation logic and user interaction, services handle networking and ViewModel coordinates state


import UIKit

final class ProfileViewController: UIViewController {
    @IBOutlet private weak var errorLabel: UILabel!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var idLabel: UILabel!
    @IBOutlet private weak var emailLabel: UILabel!
    @IBOutlet private weak var phoneLabel: UILabel!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    
    private lazy var viewModel: ProfileViewModel = { //Lazy load so we only initialize upon first use
        let client = NetworkClient()
        let cache = inMemoryCache()
        let service = UserService(client: client, cache: cache)
        return ProfileViewModel(service: service)
    }()
    
    override func viewDidLoad()  {
        super.viewDidLoad()
        bind() //Create bindings for our viewModel
        resetUI() //Reset UI back to default, as if you just loaded up
    }
    
    private func bind() {
        self.viewModel.onLoadingChanged = { [weak self] hasChanged in
            guard let self else { return }
            switch hasChanged {
            case true:
                self.spinner.startAnimating()
            case false:
                self.spinner.stopAnimating()
            }
        }
        
        self.viewModel.onUserLoaded = { [weak self] user in
            guard let self else { return }
            self.errorLabel.text = ""
            self.nameLabel.text = user.name
            self.idLabel.text = "\(user.id)"
            self.emailLabel.text = user.email
            self.phoneLabel.text = user.phone
        }
        
        self.viewModel.onError = { [weak self] error in
            guard let self else { return }
            self.errorLabel.textColor = .red
            self.errorLabel.text = error
        }
        
        self.viewModel.onRetry = { [weak self] attempt, maxAttempt in
            guard let self else { return }
            self.errorLabel.text = "Retrying Attempt \(attempt) of \(maxAttempt)"
        }
        
    }
    
    private func resetUI() {
        nameLabel.text = ""
        emailLabel.text = ""
        idLabel.text = ""
        phoneLabel.text = ""
        errorLabel.text = ""
        spinner.hidesWhenStopped = true
        spinner.stopAnimating()
    }
    
    @IBAction private func loadTapped(_ sender: UIButton) {
        viewModel.loadUser(forceRefresh: false)
    }
    
    @IBAction private func refreshTapped(_ sender: UISwitch) {
        viewModel.loadUser(forceRefresh: true)
    }
    
    
    
    
}
