//
//  Test.swift
//  Clicore
//
//  Created by Tony Smith on 29/12/2025.
//

import Testing
import Clicore
import Foundation


struct PathTest {

    // MARK: - GetFullPath()

    @Test func testGetFullPathGoodDots() async throws {

        let path = "../example"
        let aPath = Path.getFullPath(path)
        #expect(!aPath.contains(".."))
    }


    @Test func testGetGoodPathGoodDot() async throws {

        let path = "./example/../../test"
        let aPath = Path.getFullPath(path)
        #expect(!aPath.contains(".") && !aPath.contains(".."))
    }


    // MARK: - ProcessRelativePath()

    @Test func testProcessRelativePath() async throws {

        let path = "/example/test/folder/../../../"
        let aPath = Path.processRelativePath(path)
        if ProcessInfo.processInfo.processName == "xctest" {
            // Xcode CMD-U path
            #expect(aPath == "/tmp")
        } else {
            // CLI `swift test` path -- update for YOUR environment
            #expect(aPath == "/Users/smitty/GitHub/clicore")
        }
    }


    // MARK: - DoesPathReferenceDirectory()

    @Test func testDoesPathReferenceDirectoryWithDir() async throws {

        let path = "/"
        #expect(Path.doesPathReferenceDirectory(path))
    }


    @Test func testDoesPathReferenceDirectoryWithFile() async throws {

        let path = "/tmp/test"
        defer { try? FileManager.default.removeItem(atPath: path) }
        do {
            try "test".write(toFile: path, atomically: true, encoding: .utf8)
            #expect(!Path.doesPathReferenceDirectory(path))
        } catch {
            #expect(Bool(false))
        }
    }


    // MARK: - getFileBytes()

    @Test func testDoesGetFileBytesValidFile() async throws {

        let path = "/tmp/test"
        defer { try? FileManager.default.removeItem(atPath: path) }
        do {
            try "test".write(toFile: path, atomically: true, encoding: .utf8)
            let readback = Path.getFileBytes(path)
            switch readback {
                case .success(let bytes):
                    #expect(bytes.count == 4)
                case .failure(let error):
                    #expect(error.code == .missingFile)
            }
        } catch {
            #expect(Bool(false))
        }
    }


    @Test func testDoesGetFileBytesNonexistentFile() async throws {

        let path = "/tmp/testz"
        let readback = Path.getFileBytes(path)
        switch readback {
            case .success(let bytes):
                #expect(bytes.isEmpty)
            case .failure(let error):
                #expect(error.code == .missingFile)
        }
    }


    @Test func testDoesGetFileBytessDir() async throws {

        let path = "/private/var/"
        let readback = Path.getFileBytes(path)
        switch readback {
            case .success(let bytes):
                #expect(bytes.isEmpty)
            case .failure(let error):
                #expect(error.code == .fileIsDirectory)
        }
    }


    @Test func testDoesGetFileContentsEmptyFile() async throws {

        let path = "/tmp/clicore_empty_test"
        defer { try? FileManager.default.removeItem(atPath: path) }
        try "".write(toFile: path, atomically: true, encoding: .utf8)
        let readback = Path.getFileBytes(path)
        switch readback {
            case .success(let bytes):
                #expect(bytes.isEmpty)
            case .failure(_):
                #expect(Bool(false))
        }
    }


    // MARK: - GetFullPath() additional

    @Test func testGetFullPathAbsolute() {

        let aPath = Path.getFullPath("/usr/bin")
        #expect(aPath == "/usr/bin")
    }


    @Test func testGetFullPathTilde() {

        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let aPath = Path.getFullPath("~")
        #expect(aPath == home)
    }


    @Test func testGetFullPathBareFilename() {

        let aPath = Path.getFullPath("example.txt")
        #expect(aPath.hasPrefix("/") && aPath.hasSuffix("/example.txt"))
    }


    // MARK: - DoesPathReferenceDirectory() additional

    @Test func testDoesPathReferenceDirectoryNonexistent() {

        #expect(!Path.doesPathReferenceDirectory("/tmp/nonexistent_clicore_xyz"))
    }

}
