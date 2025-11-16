//
//  ShortcutEditorView.swift
//  QuickLauncher
//
//  Created by wangxin on 2025/11/16.
//


import SwiftUI
import AppKit

struct ShortcutEditorView: View {
    @Environment(\.dismiss) private var dismiss

    @State var draft: ShortcutMapping
    let isNew: Bool
    let onSave: (ShortcutMapping) -> Void

    @State private var message: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(isNew ? "新增快捷映射" : "编辑快捷映射")
                .font(.title3)
                .bold()

            formSection

            if !message.isEmpty {
                Text(message)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }

            HStack {
                Spacer()
                Button("取消") {
                    dismiss()
                }
                Button("保存") {
                    save()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(draft.keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                          draft.targetPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.top, 8)
        }
        .padding(16)
        .frame(minWidth: 520)
    }

    private var formSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("关键词：")
                    .frame(width: 70, alignment: .trailing)
                TextField("例如 wx", text: $draft.keyword)
            }

            HStack {
                Text("目标路径：")
                    .frame(width: 70, alignment: .trailing)
                TextField("选择一个 App / 文件 / 目录 / 输入 URL", text: $draft.targetPath)
                Button("选择…") {
                    pickTarget()
                }
            }

            HStack {
                Text("图标路径：")
                    .frame(width: 70, alignment: .trailing)
                TextField("可选，只支持 .icns", text: $draft.iconPath.bound)
                Button("选择…") {
                    pickIcon()
                }
            }

            HStack {
                Text("类型：")
                    .frame(width: 70, alignment: .trailing)
                Picker("", selection: $draft.type) {
                    ForEach(ShortcutType.allCases) { t in
                        Text(t.displayName).tag(t)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .frame(width: 260)
            }
        }
    }

    // MARK: - Actions

    private func pickTarget() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "选择目标"

        if panel.runModal() == .OK, let url = panel.url {
            draft.targetPath = url.path
        }
    }

    private func pickIcon() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.allowedFileTypes = ["icns"]
        panel.allowsMultipleSelection = false
        panel.prompt = "选择图标 (.icns)"

        if panel.runModal() == .OK, let url = panel.url {
            draft.iconPath = url.path
        }
    }

    private func save() {
        let kw = draft.keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        let target = draft.targetPath.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !kw.isEmpty, !target.isEmpty else {
            message = "关键词和目标路径不能为空"
            return
        }

        onSave(draft)
        dismiss()
    }
}

// 小工具：把 Optional<String> 绑定成非 Optional，方便 TextField 使用
private extension Binding where Value == String? {
    var bound: Binding<String> {
        Binding<String>(
            get: { self.wrappedValue ?? "" },
            set: { self.wrappedValue = $0.isEmpty ? nil : $0 }
        )
    }
}
