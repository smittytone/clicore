/*
    clicore
    path.swift

    Copyright © 2026 Tony Smith. All rights reserved.

    MIT License
    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sub-license, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NON-INFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
*/

import Foundation


// MARK: - Path Processing Functions

public struct Path {

    /**
     Convert a partial path to an absolute path.

     - Parameters:
        - relativePath The partial path.

     - Returns: The generated absolute path.
     */
    public static func getFullPath(_ relativePath: String) -> String {

        // Standardise the path as best as we can (this covers most cases)
        var absolutePath = relativePath.standardizedPath

        // Check for a unresolved relative path -- and if it is one, resolve it
        // NOTE This includes raw filenames
        if absolutePath.contains("..") || !absolutePath.hasPrefix("/") {
            absolutePath = processRelativePath(absolutePath)
        }

        // Return the absolute path
        return absolutePath
    }


    /**
     Add the the current working directory to the supplied relative path - and then resolve it.

     - Parameters:
        - relativePath The partial path.

     - Returns: The generated absolute path.
     */
    public static func processRelativePath(_ relativePath: String) -> String {

        let absolutePath = FileManager.default.currentDirectoryPath + "/" + relativePath
        return absolutePath.standardizedPath
    }


    /**
     Check if a path references a directory.

     - Parameters:
        - absolutePath An absolute path to a file or directory.

     - Returns: `true` if the path references an existing directory, otherwise `false`.
     */
    public static func doesPathReferenceDirectory(_ absolutePath: String) -> Bool {

        let fileURL = URL(fileURLWithPath: absolutePath)
        guard let value = try? fileURL.resourceValues(forKeys: [.isDirectoryKey]) else { return false }
        guard let isDirectory = value.isDirectory else { return false }
        return isDirectory
    }


    /**
     Check if a path references a regular file.

     FROM 0.10.0

     - Parameters:
        - absolutePath An absolute path to a file or directory.

     - Returns: `true` if the path references an existing directory, otherwise `false`.
     */
    public static func doesPathReferenceFile(_ absolutePath: String) -> Bool {

        let fileURL = URL(fileURLWithPath: absolutePath)
        guard let value = try? fileURL.resourceValues(forKeys: [.isRegularFileKey]) else { return false }
        guard let isFile = value.isRegularFile else { return false }
        return isFile
    }


    /**
     Load a named file's contents into Data.

     DEPRECATED -- THIS WILL BE REMOVED IN A FUTURE VERSION. USE `getFileBytes()` INSTEAD.
     - Parameters:
        - filePath: An absolute path to a file.

     - Returns: The file data, or an empty array on error.
     */
    public static func getFileContents(_ filePath: String) -> Result<ArraySlice<UInt8>, PathError> {

        return getFileBytes(filePath)
    }


    /**
     Load a named file's contents into a raw byte array.

     FROM 0.10.0

     - Parameters:
        - filePath: An absolute path to a file.

     - Returns: A Result containing the slice of a byte array (success) or an error (failure).
     */
    public static func getFileBytes(_ filePath: String) -> Result<ArraySlice<UInt8>, PathError> {

        let result = getFileData(filePath)
        switch result {
            case .failure(let error):
                return .failure(error)
            case .success(let data):
                return .success(data.byteSlice)
        }
    }


    /**
     Load a named file's contents into a Data object.

     FROM 0.10.0

     - Parameters:
        - filePath: An absolute path to a file.

     - Returns: A Result containing the data (success) or an error (failure).
     */
    public static func getFileData(_ filePath: String) -> Result<Data, PathError> {

        let fileURL: URL
        if #available(macOS 13, *) {
            fileURL = URL(filePath: filePath, directoryHint: .notDirectory)
        } else {
            fileURL = URL(fileURLWithPath: filePath, isDirectory: false)
        }

        do {
            let data = try Data(contentsOf: fileURL)
            return .success(data)
        } catch let error as NSError {
            let underErr = error.userInfo[NSUnderlyingErrorKey] as! NSError
            switch underErr.code {
                case PosixError.fileIsDirectory:
                    return .failure(PathError(code: .fileIsDirectory, text: underErr.localizedDescription))
                case PosixError.fileNotFound:
                    return .failure(PathError(code: .missingFile, text: underErr.localizedDescription))
                default:
                    return .failure(PathError(code: .badFileRead, text: underErr.localizedDescription))
            }
        }
    }
}
