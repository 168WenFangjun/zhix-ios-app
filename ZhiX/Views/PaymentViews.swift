import SwiftUI
import PassKit

struct PaywallView: View {
    let article: Article
    @Environment(\.dismiss) var dismiss
    @State private var showPaymentSheet = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()
                Image(systemName: "lock.open.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                Text("解锁文章").font(.title).fontWeight(.bold)
                Text(article.title)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)

                VStack(spacing: 12) {
                    HStack {
                        Text("支付方式")
                        Spacer()
                        Image(systemName: "apple.logo")
                        Text("Apple Pay").fontWeight(.medium)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)

                ApplePayButton(action: { showPaymentSheet = true })
                    .frame(height: 50)
                    .padding(.horizontal)

                if let error = errorMessage {
                    Text(error).font(.caption).foregroundColor(.red).padding(.horizontal)
                }
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
            .sheet(isPresented: $showPaymentSheet) {
                ApplePaymentView(
                    label: article.title,
                    amount: 9.99,
                    productType: "membership",
                    productId: article.id
                ) { success, error in
                    if success {
                        dismiss()
                    } else {
                        errorMessage = error
                    }
                }
            }
        }
    }
}

struct ApplePayButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "apple.logo")
                Text("使用 Apple Pay")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.black)
            .cornerRadius(12)
        }
    }
}

struct ApplePaymentView: UIViewControllerRepresentable {
    let label: String
    let amount: Double
    let productType: String
    let productId: Int
    let completion: (Bool, String?) -> Void

    func makeUIViewController(context: Context) -> PKPaymentAuthorizationViewController {
        let request = PKPaymentRequest()
        request.merchantIdentifier = Bundle.main.object(forInfoDictionaryKey: "APPLE_MERCHANT_ID") as? String
            ?? "merchant.com.zhix.club"
        request.supportedNetworks = [.visa, .masterCard, .chinaUnionPay]
        request.merchantCapabilities = [.capability3DS, .capabilityEMV]
        request.countryCode = "CN"
        request.currencyCode = "CNY"
        request.paymentSummaryItems = [
            PKPaymentSummaryItem(label: label, amount: NSDecimalNumber(value: amount))
        ]
        let vc = PKPaymentAuthorizationViewController(paymentRequest: request)!
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: PKPaymentAuthorizationViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(label: label, amount: amount, productType: productType, productId: productId, completion: completion)
    }

    final class Coordinator: NSObject, PKPaymentAuthorizationViewControllerDelegate {
        let label: String
        let amount: Double
        let productType: String
        let productId: Int
        let completion: (Bool, String?) -> Void

        init(label: String, amount: Double, productType: String, productId: Int, completion: @escaping (Bool, String?) -> Void) {
            self.label = label
            self.amount = amount
            self.productType = productType
            self.productId = productId
            self.completion = completion
        }

        func paymentAuthorizationViewController(
            _ controller: PKPaymentAuthorizationViewController,
            didAuthorizePayment payment: PKPayment,
            handler complete: @escaping (PKPaymentAuthorizationResult) -> Void
        ) {
            Task {
                do {
                    let orderId = "order_\(UUID().uuidString.replacingOccurrences(of: "-", with: ""))"
                    _ = try await APIService.shared.processApplePayment(
                        tokenData: payment.token.paymentData,
                        amount: amount,
                        productType: productType,
                        productId: productId,
                        orderId: orderId
                    )
                    complete(PKPaymentAuthorizationResult(status: .success, errors: nil))
                    completion(true, nil)
                } catch {
                    complete(PKPaymentAuthorizationResult(status: .failure, errors: [error]))
                    completion(false, error.localizedDescription)
                }
            }
        }

        func paymentAuthorizationViewControllerDidFinish(_ controller: PKPaymentAuthorizationViewController) {
            controller.dismiss(animated: true)
        }
    }
}

struct MembershipView: View {
    @Environment(\.dismiss) var dismiss
    @State private var showPaymentSheet = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 12) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.orange)
                        Text("升级会员")
                            .font(.system(size: 36, weight: .bold))
                        Text("解锁所有付费内容")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 40)

                    VStack(alignment: .leading, spacing: 20) {
                        FeatureRow(icon: "checkmark.circle.fill", title: "无限阅读", description: "畅读所有付费文章")
                        FeatureRow(icon: "sparkles", title: "无广告", description: "享受纯净阅读体验")
                        FeatureRow(icon: "bolt.fill", title: "优先支持", description: "获得优先客服支持")
                        FeatureRow(icon: "gift.fill", title: "专属内容", description: "访问会员专属文章")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)

                    VStack(spacing: 16) {
                        Text("¥39.99/月")
                            .font(.system(size: 48, weight: .bold))
                        ApplePayButton(action: { showPaymentSheet = true })
                            .frame(height: 56)
                    }

                    if let error = errorMessage {
                        Text(error).font(.caption).foregroundColor(.red)
                    }

                    Text("订阅将自动续费，可随时取消")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") { dismiss() }
                }
            }
            .sheet(isPresented: $showPaymentSheet) {
                ApplePaymentView(
                    label: "极志社区会员",
                    amount: 39.99,
                    productType: "membership",
                    productId: 0
                ) { success, error in
                    if success {
                        dismiss()
                    } else {
                        errorMessage = error
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(description).font(.subheadline).foregroundColor(.secondary)
            }
        }
    }
}
