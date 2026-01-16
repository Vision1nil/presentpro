//
//  AuthField.swift
//  PresentPro
//
//  Created by Harshit Agrawal on 1/13/26.
//

import SwiftUI

struct AuthField: View {
    let title: String
    let systemImage: String
    let textContentType: UITextContentType?
    let keyboardType: UIKeyboardType
    let isSecure: Bool
    @Binding var text: String

    init(title: String,
         systemImage: String,
         textContentType: UITextContentType? = nil,
         keyboardType: UIKeyboardType = .default,
         isSecure: Bool = false,
         text: Binding<String>) {
        self.title = title
        self.systemImage = systemImage
        self.textContentType = textContentType
        self.keyboardType = keyboardType
        self.isSecure = isSecure
        _text = text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(PresentProTheme.Colors.textSecondary)

            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .foregroundStyle(PresentProTheme.Colors.textSecondary)
                    .frame(width: 18)

                Group {
                    if isSecure {
                        SecureField("", text: $text)
                    } else {
                        TextField("", text: $text)
                    }
                }
                .textContentType(textContentType)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(PresentProTheme.Colors.textPrimary)
            }
            .padding(.horizontal, 14)
            .frame(height: PresentProTheme.Metrics.fieldHeight)
            .background(PresentProTheme.Colors.fieldFill)
            .clipShape(RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: PresentProTheme.Metrics.cornerRadius, style: .continuous)
                    .stroke(PresentProTheme.Colors.fieldStroke, lineWidth: 1)
            )
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        AuthField(title: "Email",
                  systemImage: "envelope",
                  textContentType: .emailAddress,
                  keyboardType: .emailAddress,
                  text: .constant("test@example.com"))
        AuthField(title: "Password",
                  systemImage: "lock",
                  textContentType: .password,
                  isSecure: true,
                  text: .constant("secret"))
    }
    .padding()
    .background(AuthBackgroundView())
}

