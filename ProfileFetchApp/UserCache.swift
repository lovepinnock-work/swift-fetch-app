//
//  UserCache.swift
//  ProfileFetchApp
//
//  Created by Love Pinnock on 1/12/26.
//

import Foundation
import CryptoKit

protocol UserCacheProtocol {
    func getUser() -> User?
    func save(userStruct user: User) -> Void
    func clear()
}

final class inMemoryCache: UserCacheProtocol {
    private var _user: User?
    
    func getUser() -> User? { _user }
    
    func save(userStruct user: User) { _user = user }
    
    func clear() { _user = nil }
}
