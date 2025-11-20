import SwiftUI

struct ContentView: View {
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var termsConditions: Bool = false
    @State private var consent: Bool = false
    @State private var showError: Bool = false
    @State private var showTOSAlert: Bool = false
    @State private var showConsentAlert: Bool = false
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer()
                
                TextField("Username", text: $username)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(8)
                    .padding(.horizontal)
                    .padding(.vertical)
                
                SecureField("Password", text: $password)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(8)
                    .padding(.horizontal)
                    .padding(.bottom, 7)

                VStack(alignment: .leading, spacing: 7) {
                    HStack {
                        Button(action: {
                            termsConditions.toggle()
                        }) {
                            Image(systemName: termsConditions ? "checkmark.square.fill" : "square")
                                .foregroundColor(termsConditions ? .blue : .gray)
                                .font(.system(size: 16))
                        }
                        Text("Agree to terms and conditions")
                            .font(.system(size: 16))
                            .onTapGesture {
                                termsConditions.toggle()
                            }
                        Spacer()
                    }

                    HStack {
                        Button(action: {
                            consent.toggle()
                        }) {
                            Image(systemName: consent ? "checkmark.square.fill" : "square")
                                .foregroundColor(consent ? .blue : .gray)
                                .font(.system(size: 16))
                        }
                        Text("Parental consent")
                            .font(.system(size: 16))
                            .onTapGesture {
                                consent.toggle()
                            }
                        Spacer()
                        
                    }
                }
                .padding(.bottom)
                .padding(.horizontal, 21)
                .padding(.top, 10)

                Button(action: {
                    // Clear all previous error messages
                    showError = false
                    showTOSAlert = false
                    showConsentAlert = false
                    
                    let isValidUsername = username.lowercased() == "s12345678"
                    let isValidPassword = password == "123"
                    
                    if isValidUsername && isValidPassword {
                        if termsConditions {
                            if consent {
                                isLoggedIn = true
                            } else {
                                showConsentAlert = true
                            }
                        } else {
                            showTOSAlert = true
                        }
                    } else {
                        showError = true
                    }
                }) {
                    Text("Login")
                        .bold()
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#004b87"))
                        .cornerRadius(8)
                        .padding(.horizontal)
                }
                
                if showError {
                    Text("Invalid username or password.")
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.top)
                } else if showTOSAlert {
                    Text("Accept the terms and conditions.")
                        .foregroundColor(.red)
                        .font(.caption)
                        .padding(.top)
                } else if showConsentAlert {
                    Text("Get parental consent to continue.")
                        .foregroundColor(.red)
                        .font(.caption)
                        .bold()
                        .padding(.top)
                }
            }
            .navigationBarBackButtonHidden()
            .background(Color(.systemBackground))
            .ignoresSafeArea(.keyboard)
            .padding()
        }
    }
}


#Preview {
    ContentView()
}
