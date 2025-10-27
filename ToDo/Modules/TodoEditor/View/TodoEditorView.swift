//
//  Untitled.swift
//  ToDo
//
//  Created by Данила Спиридонов on 26.10.2025.
//

import SwiftUI

struct TodoEditorView: View {
    @StateObject var presenter: TodoEditorPresenter
    @FocusState private var focusTitle: Bool
    @FocusState private var focusDesc: Bool
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                TextField("Название", text: $presenter.title, axis: .vertical)
                    .font(.system(size: 34, weight: .bold))
                    .focused($focusTitle)
                    .textFieldStyle(.plain)
                
                if let date = presenter.createdAt {
                    Text(Self.dateFormatter.string(from: date))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text(Self.dateFormatter.string(from: Date()))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                ZStack(alignment: .topLeading) {
                    if presenter.desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("Описание")
                            .font(.title3)
                            .foregroundStyle(.placeholder)
                            .padding(.top, 8)
                            .padding(.leading, 2)
                    }
                    TextField("", text: $presenter.desc, axis: .vertical)
                        .font(.title3)
                        .focused($focusDesc)
                        .textFieldStyle(.plain)
                        .padding(.top, 8)
                }
            }
            .padding(16)
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { }
        .onAppear { focusTitle = true }
        .onDisappear {
            presenter.persistOnDisappear()
        }
    }
    
    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd/MM/yy"
        return f
    }()
}
