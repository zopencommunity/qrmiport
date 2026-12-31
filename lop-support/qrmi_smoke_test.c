/* qrmi z/OS link/FFI smoke test.
 * Exercises the C ABI surface of the cross-compiled qrmi static library:
 * status-code string conversion and the last-error accessor. */
#include <stdio.h>

typedef int qrmi_resource_status_code_t; /* ResourceStatusCode::Online = 0 */

const char *qrmi_resource_status_code_to_string(qrmi_resource_status_code_t code);
char *qrmi_get_last_error(void);

int main(void) {
    printf("qrmi z/OS link test\n");

    const char *s = qrmi_resource_status_code_to_string(0 /* Online */);
    printf("status code str: %s\n", s ? s : "(null)");

    char *err = qrmi_get_last_error();
    printf("last error: %s\n", err ? err : "(none)");

    return 0;
}
