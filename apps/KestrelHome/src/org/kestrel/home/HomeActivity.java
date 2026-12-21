package org.kestrel.home;

import android.app.Activity;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.text.format.DateFormat;
import java.util.Date;

/**
 * Minimal Android 2.3/API 10 home screen.
 * Uses legacy public intent actions and checks availability before launching.
 */
public class HomeActivity extends Activity {
    private TextView clock;

    private static final int PHONE = 0;
    private static final int CONTACTS = 1;
    private static final int MESSAGES = 2;
    private static final int ALARMS = 3;
    private static final int SETTINGS = 4;

    private final String[] labels = {
        "Phone", "Contacts", "Messages", "Alarms", "Settings"
    };

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(16, 18, 16, 14);
        root.setBackgroundColor(0xff101820);

        TextView brand = new TextView(this);
        brand.setText("KESTREL");
        brand.setTextColor(0xfff2f5f7);
        brand.setTextSize(26);
        brand.setGravity(Gravity.CENTER);
        root.addView(brand, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 54));

        clock = new TextView(this);
        clock.setTextColor(0xffb8d8df);
        clock.setTextSize(18);
        clock.setGravity(Gravity.CENTER);
        root.addView(clock, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 46));

        for (int i = 0; i < labels.length; i++) {
            final int action = i;
            Button button = new Button(this);
            button.setText(labels[i]);
            button.setTextSize(17);
            button.setMinHeight(48);
            button.setOnClickListener(new View.OnClickListener() {
                public void onClick(View view) {
                    launch(action);
                }
            });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.FILL_PARENT, 0, 1.0f);
            lp.topMargin = 4;
            root.addView(button, lp);
        }

        setContentView(root);
        refreshClock();
    }

    @Override
    protected void onResume() {
        super.onResume();
        refreshClock();
    }

    private void refreshClock() {
        if (clock == null) return;
        String pattern = DateFormat.is24HourFormat(this) ? "EEE, dd MMM   HH:mm"
                                                         : "EEE, dd MMM   h:mm a";
        clock.setText(android.text.format.DateFormat.format(pattern, new Date()));
    }

    private Intent buildIntent(int action) {
        Intent intent;
        switch (action) {
            case PHONE:
                intent = new Intent(Intent.ACTION_DIAL);
                break;
            case CONTACTS:
                intent = new Intent(Intent.ACTION_VIEW);
                intent.setType("vnd.android.cursor.dir/contact");
                break;
            case MESSAGES:
                // This legacy MIME intent works on Android 2.x messaging apps.
                intent = new Intent(Intent.ACTION_VIEW);
                intent.setType("vnd.android-dir/mms-sms");
                break;
            case ALARMS:
                intent = new Intent("android.intent.action.SHOW_ALARMS");
                break;
            case SETTINGS:
                intent = new Intent(android.provider.Settings.ACTION_SETTINGS);
                break;
            default:
                return null;
        }
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        return intent;
    }

    private void launch(int action) {
        Intent intent = buildIntent(action);
        if (intent == null) {
            showUnavailable();
            return;
        }

        PackageManager pm = getPackageManager();
        if (pm.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY) == null) {
            showUnavailable();
            return;
        }

        try {
            startActivity(intent);
        } catch (RuntimeException error) {
            showUnavailable();
        }
    }

    private void showUnavailable() {
        android.widget.Toast.makeText(this,
            "This function is not available on this build.",
            android.widget.Toast.LENGTH_SHORT).show();
    }
}
