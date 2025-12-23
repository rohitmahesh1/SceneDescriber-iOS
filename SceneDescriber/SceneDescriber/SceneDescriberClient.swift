//import Foundation
//import UIKit
//
//struct DescribeResponse: Decodable {
//    let description: String
//}
//
//final class SceneDescriberClient {
//    static let shared = SceneDescriberClient()
//    // Use a custom URLSession with longer timeouts
//    private let session: URLSession
//
//    private init() {
//        let config = URLSessionConfiguration.default
//        config.timeoutIntervalForRequest = 300    // 5 minutes
//        config.timeoutIntervalForResource = 300   // 5 minutes
//        session = URLSession(configuration: config)
//    }
//
//    // TODO: Replace with your actual backend URL
//    //private let baseURL = URL(string: "http://127.0.0.1:8000")!
//    private let baseURL = URL(string: "http://192.168.1.126:8000")!
//    func describeScene(imageData: Data) async throws -> String {
//        var request = URLRequest(url: baseURL.appendingPathComponent("describe"))
//        request.httpMethod = "POST"
//        request.timeoutInterval = 300  
//
//        let boundary = "Boundary-\(UUID().uuidString)"
//        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
//
//        var body = Data()
//
//        // image field
//        body.append("--\(boundary)\r\n".data(using: .utf8)!)
//        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"photo.jpg\"\r\n".data(using: .utf8)!)
//        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
//        body.append(imageData)
//        body.append("\r\n".data(using: .utf8)!)
//
//        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
//        request.httpBody = body
//
//        let (data, response) = try await URLSession.shared.data(for: request)
//
//        guard let httpResponse = response as? HTTPURLResponse,
//              (200..<300).contains(httpResponse.statusCode) else {
//            throw URLError(.badServerResponse)
//        }
//
//        let decoded = try JSONDecoder().decode(DescribeResponse.self, from: data)
//        return decoded.description
//    }
//}
////
////  SceneDescriberClient.swift
////  SceneDescriber
////
////  Created by Mahesh on 12/13/25.
////

