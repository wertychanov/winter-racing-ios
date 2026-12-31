import Foundation
import UIKit

/// Resolves resources with their preferred folder first and a flat bundle fallback.
enum ResourceLocator {
    static func url(named resourceName: String, withExtension ext: String? = nil, subdirectory: String? = nil) -> URL? {
        let suppliedExtension = (resourceName as NSString).pathExtension
        let baseName = suppliedExtension.isEmpty ? resourceName : (resourceName as NSString).deletingPathExtension
        let fileExtension = ext ?? (suppliedExtension.isEmpty ? nil : suppliedExtension)
        let bundle = Bundle.main

        if let url = bundle.url(forResource: baseName, withExtension: fileExtension, subdirectory: subdirectory) { return url }
        if let url = bundle.url(forResource: baseName, withExtension: fileExtension) { return url }

        let fileName: String
        if let fileExtension, !fileExtension.isEmpty { fileName = "\(baseName).\(fileExtension)" } else { fileName = baseName }
        if let subdirectory, !subdirectory.isEmpty, let url = bundle.url(forResource: "\(subdirectory)/\(fileName)", withExtension: nil) { return url }
        if let url = bundle.url(forResource: fileName, withExtension: nil) { return url }
        return nil
    }

    static func image(named resourceName: String, subdirectory: String? = nil) -> UIImage? {
        if let url = url(named: resourceName, withExtension: "png", subdirectory: subdirectory), let image = UIImage(contentsOfFile: url.path) { return image }
        return UIImage(named: resourceName)
    }
}
