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
import android.content.pm.ResolveInfo;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/**
 * Minimal Android 2.3/API 10 home screen prototype.
 * It launches installed system activities through public intent actions.
 */
public class HomeActivity extends Activity {
    private TextView clock;

    private final String[][] shortcuts = new String[][] {
        {"Phone", "android.intent.action.DIAL"},
        {"Contacts", "android.intent.action.VIEW"},
        {"Messages", "android.intent.action.MAIN"},
        {"Clock", "android.intent.action.SHOW_ALARMS"},
        {"Settings", "android.settings.SETTINGS"}
    };

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(18, 22, 18, 18);
        root.setBackgroundColor(0xff101820);

        TextView brand = new TextView(this);
        brand.setText("KESTREL");
        brand.setTextColor(0xfff2f5f7);
        brand.setTextSize(27);
        brand.setGravity(Gravity.CENTER);
        root.addView(brand, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 58));

        clock = new TextView(this);
        clock.setTextColor(0xffb8d8df);
        clock.setTextSize(19);
        clock.setGravity(Gravity.CENTER);
        root.addView(clock, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 48));
        updateClock();

        for (int i = 0; i < shortcuts.length; i++) {
            final int index = i;
            Button button = new Button(this);
            button.setText(shortcuts[i][0]);
            button.setTextSize(18);
            button.setOnClickListener(new View.OnClickListener() {
                public void onClick(View view) {
                    launchShortcut(index);
                }
            });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.FILL_PARENT, 52);
            lp.topMargin = 5;
            root.addView(button, lp);
        }

        setContentView(root);
    }

    private void updateClock() {
        if (clock != null) {
            SimpleDateFormat format = new SimpleDateFormat(
                "EEE, dd MMM   HH:mm", Locale.getDefault());
            clock.setText(format.format(new Date()));
        }
    }

    private void launchShortcut(int index) {
        Intent intent;
        if (index == 1) {
            intent = new Intent(Intent.ACTION_VIEW);
            intent.setType("vnd.android.cursor.dir/contact");
        } else if (index == 2) {
            intent = new Intent(Intent.ACTION_MAIN);
            intent.addCategory("android.intent.category.APP_MESSAGING");
        } else {
            intent = new Intent(shortcuts[index][1]);
        }

        PackageManager pm = getPackageManager();
        ResolveInfo resolved = pm.resolveActivity(intent, 0);
        if (resolved != null) {
            try {
                startActivity(intent);
            } catch (Exception ignored) {
                showUnavailable();
            }
        } else {
            showUnavailable();
        }
    }

    private void showUnavailable() {
        android.widget.Toast.makeText(this,
            "This function is not available on this build.",
            android.widget.Toast.LENGTH_SHORT).show();
    }
}
