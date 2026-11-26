/*
    clicore
    entities.swift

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


/*
 Parent for errors encountered during path operations.
 */
public struct PathError: Error, LocalizedError {

    public var code: PathErrorKind                      = .noError
    public var text: String?                            = nil
    public var errorDescription: String? {
        switch self.code {
            case .noError:
                return nil
            case .missingFile:
                return "File doesn’t exist"
            case .badFileRead:
                if let message = text {
                    return "Could not read file: \(message)"
                }

                return "Could not read file: unknown error"
            case .fileAlreadyExists:
                return "File already exists"
            case .fileIsDirectory:
                return "Directory specified, not a file"
        }
    }
}


/*
 Word file processing error codes.
 NOTE We require raw values for these, for output as stderr codes.
*/
public enum PathErrorKind: Int, Error {

    case noError                                    = 0
    case missingFile                                = 1
    case badFileRead                                = 2
    case fileAlreadyExists                          = 12
    case fileIsDirectory                            = 13
}


public struct PosixError {

    static let fileNotFound: Int                    = 2
    static let fileIsDirectory: Int                 = 21
}
