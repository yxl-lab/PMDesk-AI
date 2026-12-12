/// Public name and localized descriptions. Keep storage and credential IDs independent.
enum Brand {
    static let name = "PMDesk AI"
    static func category(_ zh: Bool) -> String { zh ? "产品经理工作台" : "Workspace for Product Managers" }
    static func title(_ zh: Bool) -> String { name + " ｜ " + category(zh) }
    static func tagline(_ zh: Bool) -> String {
        zh ? "产品经理的一天，从这里开始。" : "Your product work, all in one place."
    }
    static func traceLinks(_ zh: Bool) -> String { zh ? "关联追踪" : "Trace links" }
}
