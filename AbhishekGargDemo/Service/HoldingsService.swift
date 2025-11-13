//
//  HoldingsService.swift
//  AbhishekGargDemo
//
//  Created by Abhishek Garg on 11/12/25.
//

import Foundation

protocol HoldingsRemoteDataSource {
    func fetchHoldings(completion: @escaping (Result<[Holding], Error>) -> Void)
}

final class HoldingsService: HoldingsRemoteDataSource {
    
    private let session: URLSession
    private let baseURL: String
    
    init(session: URLSession = .shared, baseURL: String = "https://35dee773a9ec441e9f38d5fc249406ce.api.mockbin.io/") {
        self.session = session
        self.baseURL = baseURL
    }
    
    func fetchHoldings(completion: @escaping (Result<[Holding], Error>) -> Void) {
        guard let url = URL(string: baseURL) else {
            let error = NSError(
                domain: "HoldingsService",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Invalid URL"]
            )
            completion(.failure(error))
            return
        }
        
        let task = session.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                let error = NSError(
                    domain: "HoldingsService",
                    code: -2,
                    userInfo: [NSLocalizedDescriptionKey: AppConstants.ErrorMessage.networkError]
                )
                completion(.failure(error))
                return
            }
            
            // Validate HTTP response
            if let httpResponse = response as? HTTPURLResponse,
               !(200...299).contains(httpResponse.statusCode) {
                let error = NSError(
                    domain: "HoldingsService",
                    code: httpResponse.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: "Server error: \(httpResponse.statusCode)"]
                )
                completion(.failure(error))
                return
            }
            
            do {
                let decoder = JSONDecoder()
                let decoded = try decoder.decode(HoldingsResponse.self, from: data)
                completion(.success(decoded.data.userHolding))
            } catch let decodingError as DecodingError {
                let error = NSError(
                    domain: "HoldingsService",
                    code: -3,
                    userInfo: [
                        NSLocalizedDescriptionKey: AppConstants.ErrorMessage.decodingError,
                        NSUnderlyingErrorKey: decodingError
                    ]
                )
                completion(.failure(error))
            } catch {
                completion(.failure(error))
            }
        }
        
        task.resume()
    }
}

