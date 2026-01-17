//
//  UserService.swift
//  ProfileFetchApp
//
//  Created by Love Pinnock on 1/12/26.
//
import Foundation

protocol UserServiceProtocol {
    func fetchUser(forceRefresh: Bool, completion: @escaping (Result<User, NetworkError>) -> Void, onRetry: ((Int, Int) -> Void)?)
}

final class UserService: UserServiceProtocol {
    private let client: NetworkClientProtocol
    private let cache: UserCacheProtocol
    private let retryPolicy: RetryPolicy
    
    init(client: NetworkClientProtocol, cache: UserCacheProtocol, retryPolicy: RetryPolicy = .default) {
        self.client = client
        self.cache = cache
        self.retryPolicy = retryPolicy
    }
    
    func fetchUser(forceRefresh: Bool, completion: @escaping (Result<User, NetworkError>) -> Void, onRetry: ((Int, Int) -> Void)? = nil) {
        
        if !forceRefresh, let cached = cache.getUser() { //Swifty way, use boolean in if let statement
            completion(.success(cached))
            return
        }
        //If no cached user or force refresh, retrieve user
        guard let url = URL(string: "http://localhost") else { //First use guard unwrap to attempt to decode and unwrap url optional. Guard ensures if it fails, we don't continue forward
            completion(.failure(.invalidURL))
            return
        }
        
        attemptFetch(url: url, forceRefresh: forceRefresh, completion: completion, onRetry: onRetry)
    }
    
    private func attemptFetch(url: URL, forceRefresh: Bool, completion: @escaping (Result<User, NetworkError>) -> Void, attempt: Int = 1, onRetry: ((Int, Int) -> Void)?) {
        
            client.get(url: url) { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let data):
                    let decoder = JSONDecoder()
                    do {
                        let user = try decoder.decode(User.self, from: data) //User is the type, User.self is 'type as a value'
                        self.cache.save(userStruct: user)
                        completion(.success(user))
                    } catch {
                        completion(.failure(.decodingError))
                    }
                case .failure(let error):
                    guard error.isRetryable, attempt < self.retryPolicy.maxRetries else {
                        completion(.failure(error))
                        return
                    }
                    onRetry?(attempt, self.retryPolicy.maxRetries)
                    let delay = self.retryPolicy.delay(forAttempt: attempt)
                    DispatchQueue.global().asyncAfter(deadline: .now() + delay) {
                        self.attemptFetch(url: url, forceRefresh: forceRefresh, completion: completion, attempt: attempt + 1, onRetry: onRetry)
                    }
                
                }
            }
    }

}
