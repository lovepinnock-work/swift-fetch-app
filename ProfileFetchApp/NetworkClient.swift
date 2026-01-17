//
//  NetworkClient.swift
//  ProfileFetchApp
//
//  Created by Love Pinnock on 1/12/26.
// This is the networking layer, protocol helps with abstraction and Client is generic enough for reuse

import Foundation

protocol NetworkClientProtocol { //Define a protocol to abstract networking away from ViewController/Service
    func get(url: URL, completion: @escaping (Result<Data, NetworkError>) -> Void)
}

final class NetworkClient: NetworkClientProtocol {
    func get(url: URL, completion: @escaping (Result<Data, NetworkError>) -> Void ) {
        //Simulate a random transient failure ~40% of the time
        if Double.random(in: 0...1) < 0.40 { completion(.failure(.serverError(statusCode: 429))) }
        
        DispatchQueue.global().asyncAfter(deadline: .now() + 1) {
            let json = """
                {"id": 1, "name": Lo Pin, "email": example@gmail.com, "phone": 1234567890
            """
            guard let data = json.data(using: .utf8) else {
                completion(.failure(.unknown))
                return
            }
            completion(.success(data))
        }
    }
}
