#if os(iOS)
import BackgroundTasks

extension BGTaskScheduler {
    /// Submit a task request, reporting a refusal to `onFailure`.
    ///
    /// Called directly on the caller's thread rather than hopped to another queue, so a submit cannot be
    /// reordered after a later `cancel`. `onFailure` may run on any queue.
    func submitReportingFailure(_ request: BGTaskRequest,
                                onFailure: @escaping @Sendable (Swift.Error) -> Void = { _ in }) {
        if #available(iOS 27.0, *) {
            submitTaskRequest(request) { error in
                if let error { onFailure(error) }
            }
        } else {
            submitSynchronously(request, onFailure: onFailure)
        }
    }

    @available(iOS, introduced: 13.0, deprecated: 27.0)
    private func submitSynchronously(_ request: BGTaskRequest, onFailure: (Swift.Error) -> Void) {
        do {
            try submit(request)
        } catch {
            onFailure(error)
        }
    }
}
#endif
