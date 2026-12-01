package org.chromiumos.mobile.runtime;

import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Process;
import android.os.StatFs;

import java.io.File;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/**
 * Reports host capabilities visible to an ordinary Android application.
 *
 * A visible device node is only a diagnostic clue. It does not prove that SELinux,
 * Unix permissions, the vendor hypervisor or Android's VM manager will allow this
 * application to create or control a virtual machine.
 */
public final class RuntimeCapabilityProbe {
    private RuntimeCapabilityProbe() {}

    public static List<String> collect(Context context) {
        List<String> lines = new ArrayList<>();
        PackageManager pm = context.getPackageManager();

        lines.add("Fabricante: " + safe(Build.MANUFACTURER));
        lines.add("Modelo: " + safe(Build.MODEL));
        lines.add("Android: " + Build.VERSION.RELEASE + " (API " + Build.VERSION.SDK_INT + ")");
        lines.add("Processo 64 bits: " + (Process.is64Bit() ? "sim" : "não"));
        lines.add("ABIs: " + Arrays.toString(Build.SUPPORTED_ABIS));
        lines.add("Tela sensível ao toque: " +
                (pm.hasSystemFeature(PackageManager.FEATURE_TOUCHSCREEN) ? "sim" : "não"));

        boolean avf = Build.VERSION.SDK_INT >= 34
                && pm.hasSystemFeature(PackageManager.FEATURE_VIRTUALIZATION_FRAMEWORK);
        lines.add("Android Virtualization Framework anunciado: " + (avf ? "sim" : "não"));
        lines.add("AVF: APIs de VM exigem permissão de sistema; esta checagem não concede acesso.");

        lines.add("Dispositivo /dev/kvm: " + inspectNode("/dev/kvm"));
        lines.add("Dispositivo /dev/gzvm: " + inspectNode("/dev/gzvm"));
        lines.add("Dispositivo /dev/vhost-vsock: " + inspectNode("/dev/vhost-vsock"));

        try {
            StatFs stats = new StatFs(context.getFilesDir().getAbsolutePath());
            lines.add("Espaço livre no armazenamento do app: " +
                    formatBytes(stats.getAvailableBytes()));
        } catch (RuntimeException e) {
            lines.add("Espaço livre: não foi possível consultar");
        }

        lines.add("Backend de VM: ainda não validado neste aparelho.");
        lines.add("Ambiente convidado: ainda não instalado.");
        return lines;
    }

    private static String inspectNode(String path) {
        File node = new File(path);
        if (!node.exists()) {
            return "ausente";
        }
        return "existe; leitura=" + node.canRead() + "; escrita=" + node.canWrite()
                + " (permissão efetiva ainda precisa ser testada)";
    }

    private static String formatBytes(long bytes) {
        double gib = bytes / (1024.0 * 1024.0 * 1024.0);
        return String.format(java.util.Locale.ROOT, "%.2f GiB", gib);
    }

    private static String safe(String value) {
        return value == null || value.trim().isEmpty() ? "desconhecido" : value;
    }
}
