package org.kestrel.torch;

import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;

import java.io.FileOutputStream;
import java.io.IOException;

/**
 * Minimal Cooper flashlight front-end.
 *
 * The kernel driver exposes /dev/ledflash. Its audited write interface is
 * ASCII '1\n' to enable and ASCII '0\n' to disable. The newline also
 * terminates input for the original, unpatched Cooper driver's atoi().
 * The app is platform-signed
 * and uses android.uid.system; init must grant root:system 0660 on the node.
 */
public final class TorchActivity extends Activity {
    private static final String DEVICE = "/dev/ledflash";

    private TextView status;
    private Button toggle;
    private boolean enabled;

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setGravity(Gravity.CENTER);
        root.setPadding(24, 24, 24, 24);
        root.setBackgroundColor(Color.BLACK);

        TextView title = new TextView(this);
        title.setText("KESTREL TORCH");
        title.setTextColor(Color.WHITE);
        title.setTextSize(24);
        title.setGravity(Gravity.CENTER);
        root.addView(title, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT));

        status = new TextView(this);
        status.setText("Torch is off");
        status.setTextColor(Color.LTGRAY);
        status.setTextSize(16);
        status.setGravity(Gravity.CENTER);
        LinearLayout.LayoutParams statusParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT);
        statusParams.topMargin = 28;
        statusParams.bottomMargin = 28;
        root.addView(status, statusParams);

        toggle = new Button(this);
        toggle.setText("TURN ON");
        toggle.setTextSize(20);
        toggle.setOnClickListener(new View.OnClickListener() {
            public void onClick(View view) {
                setTorch(!enabled);
            }
        });
        root.addView(toggle, new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 72));

        TextView note = new TextView(this);
        note.setText("The light switches off when this screen is left.");
        note.setTextColor(Color.GRAY);
        note.setTextSize(12);
        note.setGravity(Gravity.CENTER);
        LinearLayout.LayoutParams noteParams = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT);
        noteParams.topMargin = 20;
        root.addView(note, noteParams);

        setContentView(root);
        setTorch(false);
    }

    private void writeDevice(boolean turnOn) throws IOException {
        FileOutputStream output = null;
        try {
            output = new FileOutputStream(DEVICE);
            output.write(new byte[] { (byte) (turnOn ? '1' : '0'), (byte) '\n' });
            output.flush();
        } finally {
            if (output != null) {
                output.close();
            }
        }
    }

    private void setTorch(boolean turnOn) {
        try {
            writeDevice(turnOn);
            enabled = turnOn;
            status.setText(enabled ? "Torch is on" : "Torch is off");
            toggle.setText(enabled ? "TURN OFF" : "TURN ON");
            if (enabled) {
                getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            } else {
                getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            }
        } catch (IOException error) {
            // A failed write may have partially reached the driver. Retry OFF
            // before claiming the LED is disabled.
            boolean offConfirmed = false;
            try {
                writeDevice(false);
                offConfirmed = true;
            } catch (IOException ignored) {
            }

            enabled = !offConfirmed;
            if (enabled) {
                // Keep the activity awake and make the next tap an OFF retry.
                getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
                status.setText("Torch may still be on. Tap to retry OFF.");
                toggle.setText("TURN OFF");
            } else {
                getWindow().clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
                status.setText("Flash hardware is unavailable");
                toggle.setText("TRY AGAIN");
            }
        }
    }

    @Override
    protected void onPause() {
        if (enabled) {
            setTorch(false);
        }
        super.onPause();
    }

    @Override
    protected void onDestroy() {
        if (enabled) {
            setTorch(false);
        }
        super.onDestroy();
    }
}
