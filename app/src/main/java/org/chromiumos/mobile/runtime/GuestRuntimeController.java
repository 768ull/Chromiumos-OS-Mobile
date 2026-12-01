package org.chromiumos.mobile.runtime;

import android.content.Context;

/**
 * Contract for a future guest runtime provider.
 *
 * Implementations must report the actual backend in use. They must not label a
 * PRoot container, a software-emulated VM or a browser session as a full ChromeOS
 * installation.
 */
public interface GuestRuntimeController {
    enum State {
        NOT_INSTALLED,
        BLOCKED,
        STOPPED,
        STARTING,
        RUNNING,
        FAILED
    }

    final class Status {
        public final State state;
        public final String backend;
        public final String detail;

        public Status(State state, String backend, String detail) {
            this.state = state;
            this.backend = backend;
            this.detail = detail;
        }
    }

    Status inspect(Context context);

    void start(Context context) throws Exception;

    void stop(Context context) throws Exception;
}
