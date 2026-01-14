//
//  UserService.swift
//  ProfileFetchApp
//
//  Created by Love Pinnock on 1/12/26.
//
import Foundation

protocol UserServiceProtocol {
    func fetchUser(forceRefresh: Bool, completion: @escaping (Result<User, NetworkError>) -> Void)
}

final class UserService: UserServiceProtocol {
    private let client: NetworkClientProtocol
    private let cache: UserCacheProtocol
    
    init(client: NetworkClientProtocol, cache: UserCacheProtocol) {
        self.client = client
        self.cache = cache
    }
    
    func fetchUser(forceRefresh: Bool, completion: @escaping (Result<User, NetworkError>) -> Void) {
        // Use cached user if present
        /* Less Swifty, but correct
         if (!forceRefresh) {
            if let user = cache.getUser() {
                completion(.success(user))
                return
            }
        } */
        if !forceRefresh, let cached = cache.getUser() { //Swifty way, use boolean in if let statement
            completion(.success(cached))
            return
        }
        //If no cached user or force refresh, retrieve user
        guard let url = URL(string: "http://localhost") else { //First use guard unwrap to attempt to decode and unwrap url optional. Guard ensures if it fails, we don't continue forward
            completion(.failure(.invalidURL))
            return
        }
        
        client.get(url: url) { [weak self] result in
            guard let self else { return }
            switch result {
                case .success(let data):
                    let decoder = JSONDecoder()
                    do {
                        let user =  try decoder.decode(User.self, from: data) //User is the type, User.self is 'type as a value'
                        self.cache.save(userStruct: user)
                    } catch {
                        completion(.failure(.decodingError))
                        return
                    }
                case .failure(let error):
                    completion(.failure(error))
            }
            
        }
        
    }

}
