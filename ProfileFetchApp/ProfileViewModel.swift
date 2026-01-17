//
//  ProfileViewModel.swift
//  ProfileFetchApp
//
//  Created by Love Pinnock on 1/13/26.
//

import Foundation

final class ProfileViewModel {
    private let service: UserServiceProtocol
    
    var onLoadingChanged: ((Bool) -> Void)?
    var onUserLoaded: ((User) -> Void)?
    var onError: ((String) -> Void)?
    var onRetry: ((Int, Int) -> Void)?
    
    init(service: UserServiceProtocol) {
        self.service = service
    }
    
    func loadUser(forceRefresh: Bool) -> Void {
        onLoadingChanged?(true)
        service.fetchUser(
            forceRefresh: forceRefresh,
            completion: { [weak self] result in
                DispatchQueue.main.async {
                    self?.onLoadingChanged?(false)
                    switch result {
                    case .success(let user):
                        self?.onUserLoaded?(user)
                    case .failure(let error):
                        self?.onError?(self!.map(error))
                    }
                }
            },
            onRetry: { [weak self] retries, maxRetries in
                    guard let self else { return }
                    DispatchQueue.main.async {
                        self.onRetry?(retries, maxRetries)
                    }
                }
            )
    }
    
    private func map(_ error: NetworkError) -> String {
        switch error {
        case .decodingError: return "Decoding Error!"
        case .invalidURL: return "Invalid URL given!"
        case .serverError(let code): return "Server Failure. Error \(code)"
        case .transportError: return "Network Error Occurred!"
        case .unknown: return "Unknown Error Occurred! Please try again later."
        }
    }
    
}
