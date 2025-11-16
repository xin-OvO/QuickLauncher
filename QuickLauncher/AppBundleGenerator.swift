//
//  AppBundleGenerator.swift
//  QuickLauncher
//
//  Created by wangxin on 2025/11/16.
//


import Foundation

struct AppBundleGenerator {

    static func generate(for mapping: ShortcutMapping) throws {
        let fm = FileManager.default
        let home = fm.homeDirectoryForCurrentUser
        let baseDir = home.appendingPathComponent("Applications/QuickLaunchers", isDirectory: true)

        try fm.createDirectory(at: baseDir, withIntermediateDirectories: true)

        let safeName = mapping.keyword
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "_")

        let appDir = baseDir.appendingPathComponent("\(safeName).app", isDirectory: true)
        let contentsDir = appDir.appendingPathComponent("Contents", isDirectory: true)
        let macosDir = contentsDir.appendingPathComponent("MacOS", isDirectory: true)
        let resDir = contentsDir.appendingPathComponent("Resources", isDirectory: true)

        if fm.fileExists(atPath: appDir.path) {
            try fm.removeItem(at: appDir)
        }

        try fm.createDirectory(at: macosDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: resDir, withIntermediateDirectories: true)

        // run 脚本
        let runURL = macosDir.appendingPathComponent("run")
        let script = buildScript(for: mapping)
        try script.write(to: runURL, atomically: true, encoding: .utf8)
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: runURL.path)

        // Info.plist
        let infoURL = contentsDir.appendingPathComponent("Info.plist")
        let plistData = try buildInfoPlistData(for: mapping, bundleName: safeName)
        try plistData.write(to: infoURL)

        // 图标（只简单支持 .icns）
        if let iconPath = mapping.iconPath, !iconPath.isEmpty {
            let src = URL(fileURLWithPath: iconPath)
            let dst = resDir.appendingPathComponent("icon.icns")
            try fm.copyItem(at: src, to: dst)
        }
    }

    private static func buildScript(for mapping: ShortcutMapping) -> String {
        let target = mapping.targetPath
        switch mapping.type {
        case .url:
            return """
            #!/bin/zsh
            open "\(target)"
            """
        case .app, .file, .folder:
            return """
            #!/bin/zsh
            open "\(target)"
            """
        }
    }

    private static func buildInfoPlistData(for mapping: ShortcutMapping,
                                           bundleName: String) throws -> Data {

        // 用 id 做一部分，防止复用旧的 bundleId（后面解释）
        let bundleId = "local.quicklauncher.\(bundleName).\(mapping.id.uuidString)"

        var dict: [String: Any] = [
            "CFBundleName": bundleName,
            "CFBundleDisplayName": bundleName,
            "CFBundleIdentifier": bundleId,
            "CFBundleVersion": "1.0",
            "CFBundleShortVersionString": "1.0",
            "CFBundlePackageType": "APPL",
            "CFBundleExecutable": "run",
            "LSUIElement": true,
            // 关键：告诉系统这货优先按 arm64 对待，不要默认走 Rosetta
            "LSArchitecturePriority": ["arm64"]
        ]

        if mapping.iconPath != nil {
            dict["CFBundleIconFile"] = "icon"
        }

        return try PropertyListSerialization.data(fromPropertyList: dict,
                                                  format: .xml,
                                                  options: 0)
    }

}
