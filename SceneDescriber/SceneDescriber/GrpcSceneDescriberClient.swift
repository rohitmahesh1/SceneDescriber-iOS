//
//  GrpcSceneDescriberClient.swift
//  SceneDescriber
//
//  gRPC Swift 2 client wrapper for scenedescriber.SceneService
//

import Foundation
import UIKit
import GRPCCore
import GRPCNIOTransportHTTP2
import SwiftProtobuf

final class GrpcSceneDescriberClient {

    //static let shared = GrpcSceneDescriberClient(host: "127.0.0.1")  // for easy access
    static let shared = GrpcSceneDescriberClient(host: "192.168.1.126")

    let host: String
    let port: Int

    /// - Simulator: host = "127.0.0.1"
    /// - Real device: host = your Mac’s LAN IP (e.g. "192.168.1.42")
    init(host: String, port: Int = 50051) {
        self.host = host
        self.port = port
    }

    // MARK: - SayHello

    /// Calls the SayHello RPC on scenedescriber.SceneService
    func sayHello(name: String) async throws -> String {
        let request = Scenedescriber_GreetRequest.with {
            $0.name = name
        }

        let reply: Scenedescriber_GreetReply = try await withGRPCClient(
            transport: try .http2NIOPosix(
                target: .dns(host: host, port: port),
                transportSecurity: .plaintext
            )
        ) { client in
            let greeter = Scenedescriber_SceneService.Client(wrapping: client)
            return try await greeter.sayHello(request)
        }

        return reply.message
    }

    // MARK: - DescribeScene

    func describeScene(
        image: UIImage,
        filename: String = "scene.jpg"
    ) async throws -> String {
        guard let jpegData = image.jpegData(compressionQuality: 0.9) else {
            throw NSError(
                domain: "GrpcSceneDescriberClient",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to encode image as JPEG"]
            )
        }

        let request = Scenedescriber_ImageRequest.with {
            $0.image = jpegData
            $0.filename = filename
        }

        let reply: Scenedescriber_SceneReply = try await withGRPCClient(
            transport: try .http2NIOPosix(
                target: .dns(host: host, port: port),
                transportSecurity: .plaintext
            )
        ) { client in
            let sceneClient = Scenedescriber_SceneService.Client(wrapping: client)
            return try await sceneClient.describeScene(request)
        }

        return reply.text
    }

    // MARK: - AskAboutScene

    func askAboutScene(
        image: UIImage,
        question: String,
        filename: String = "scene.jpg"
    ) async throws -> String {
        guard let jpegData = image.jpegData(compressionQuality: 0.9) else {
            throw NSError(
                domain: "GrpcSceneDescriberClient",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to encode image as JPEG"]
            )
        }

        let request = Scenedescriber_SceneQuestionRequest.with {
            $0.image = jpegData
            $0.filename = filename
            $0.question = question
        }

        let reply: Scenedescriber_SceneReply = try await withGRPCClient(
            transport: try .http2NIOPosix(
                target: .dns(host: host, port: port),
                transportSecurity: .plaintext
            )
        ) { client in
            let sceneClient = Scenedescriber_SceneService.Client(wrapping: client)
            return try await sceneClient.askAboutScene(request)
        }

        return reply.text
    }

    // MARK: - OCR

    func ocrImage(
        image: UIImage,
        filename: String = "ocr.jpg"
    ) async throws -> String {
        guard let jpegData = image.jpegData(compressionQuality: 0.9) else {
            throw NSError(
                domain: "GrpcSceneDescriberClient",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to encode image as JPEG"]
            )
        }

        let request = Scenedescriber_ImageRequest.with {
            $0.image = jpegData
            $0.filename = filename
        }

        let reply: Scenedescriber_OcrReply = try await withGRPCClient(
            transport: try .http2NIOPosix(
                target: .dns(host: host, port: port),
                transportSecurity: .plaintext
            )
        ) { client in
            let sceneClient = Scenedescriber_SceneService.Client(wrapping: client)
            return try await sceneClient.ocrImage(request)
        }

        return reply.text
    }
}
