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
}
