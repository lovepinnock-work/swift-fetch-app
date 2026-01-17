//
//  NetworkError.swift
//  ProfileFetchApp
//
//  Created by Love Pinnock on 1/12/26.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case transportError(underlying: Error)
    case serverError(statusCode: Int)
    case decodingError
    case unknown
    
    var isRetryable: Bool { // Computed property
        switch self {
        case .invalidURL, .decodingError:
            return false
        case .transportError, .unknown:
            return true
        case .serverError(let code):
            return code == 429 || (500...599).contains(code)
        }
    }
}
