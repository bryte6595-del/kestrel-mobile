package org.kestrel.home;

import android.app.Activity;
import android.app.AlertDialog;
import android.os.Bundle;
import android.os.Handler;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.text.format.DateFormat;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.List;

/**
 * Minimal Android 2.3/API 10 home screen.
 * Uses public intent actions and a dynamic app list, with no background service.
 */
public class HomeActivity extends Activity {
    private TextView clock;
    private final Handler clockHandler = new Handler();

    private static final int PHONE = 0;
    private static final int CONTACTS = 1;
    private static final int MESSAGES = 2;
    private static final int ALARMS = 3;
    private static final int NOTES = 4;
    private static final int TORCH = 5;
    private static final int APPS = 6;

    private final String[] labels = {
        "Phone", "Contacts", "Messages", "Alarms", "Notes", "Torch", "All apps"
    };

    // Align updates to the next wall-clock minute instead of drifting from launch time.
    private final Runnable clockTick = new Runnable() {
        public void run() {
            refreshClock();
            long untilNextMinute = 60000L - (System.currentTimeMillis() % 60000L);
            clockHandler.postDelayed(this, untilNextMinute);
        }
    };

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(16, 12, 16, 10);
        root.setBackgroundColor(0xff101820);

        TextView brand = new TextView(this);
        brand.setText("KESTREL");
        brand.setTextColor(0xfff2f5f7);
        brand.setTextSize(26);
        brand.setGravity(Gravity.CENTER);
        root.addView(brand, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 50));

        clock = new TextView(this);
        clock.setTextColor(0xffb8d8df);
        clock.setTextSize(18);
        clock.setGravity(Gravity.CENTER);
        root.addView(clock, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 42));

        // Keep branding and clock visible while allowing the shortcuts to scroll
        // on the Cooper's small display and with larger accessibility font scales.
        ScrollView shortcuts = new ScrollView(this);
        shortcuts.setFillViewport(true);
        LinearLayout shortcutList = new LinearLayout(this);
        shortcutList.setOrientation(LinearLayout.VERTICAL);

        for (int i = 0; i < labels.length; i++) {
            final int action = i;
            Button button = new Button(this);
            button.setText(labels[i]);
            button.setTextSize(17);
            button.setMinHeight(54);
            button.setOnClickListener(new View.OnClickListener() {
                public void onClick(View view) {
                    if (action == APPS) {
                        showApps();
                    } else {
                        launch(action);
                    }
                }
            });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.FILL_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT);
            lp.topMargin = 3;
            shortcutList.addView(button, lp);
        }

        shortcuts.addView(shortcutList, new ScrollView.LayoutParams(
            ScrollView.LayoutParams.FILL_PARENT,
            ScrollView.LayoutParams.WRAP_CONTENT));
        root.addView(shortcuts, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 0, 1.0f));

        setContentView(root);
        refreshClock();
    }

    @Override
    protected void onResume() {
        super.onResume();
        clockHandler.removeCallbacks(clockTick);
        clockHandler.post(clockTick);
    }

    @Override
    protected void onPause() {
        clockHandler.removeCallbacks(clockTick);
        super.onPause();
    }

    private void refreshClock() {
        if (clock == null) return;
        String pattern = DateFormat.is24HourFormat(this) ? "EEE, dd MMM   HH:mm"
                                                         : "EEE, dd MMM   h:mm a";
        clock.setText(DateFormat.format(pattern, new Date()));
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
                intent = new Intent(Intent.ACTION_VIEW);
                intent.setType("vnd.android-dir/mms-sms");
                break;
            case ALARMS:
                intent = new Intent("android.intent.action.SHOW_ALARMS");
                break;
            case NOTES:
                intent = new Intent();
                intent.setClassName("org.kestrel.notes",
                                    "org.kestrel.notes.NotesActivity");
                break;
            case TORCH:
                intent = new Intent();
                intent.setClassName("org.kestrel.torch",
                                    "org.kestrel.torch.TorchActivity");
                break;
            default:
                return null;
        }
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

    private void showApps() {
        final PackageManager pm = getPackageManager();
        Intent query = new Intent(Intent.ACTION_MAIN);
        query.addCategory(Intent.CATEGORY_LAUNCHER);

        final List<ResolveInfo> discovered = pm.queryIntentActivities(query, 0);
        final List<ResolveInfo> apps = new ArrayList<ResolveInfo>();
        for (int i = 0; i < discovered.size(); i++) {
            ResolveInfo candidate = discovered.get(i);
            // The home screen is not a useful destination inside its own app drawer.
            if (!getPackageName().equals(candidate.activityInfo.packageName)) {
                apps.add(candidate);
            }
        }
        Collections.sort(apps, new ResolveInfo.DisplayNameComparator(pm));

        if (apps.size() == 0) {
            showUnavailable();
            return;
        }

        CharSequence[] names = new CharSequence[apps.size()];
        for (int i = 0; i < apps.size(); i++) {
            names[i] = apps.get(i).loadLabel(pm);
        }

        new AlertDialog.Builder(this)
            .setTitle("Applications")
            .setItems(names, new DialogInterface.OnClickListener() {
                public void onClick(DialogInterface dialog, int which) {
                    ResolveInfo app = apps.get(which);
                    Intent launch = new Intent(Intent.ACTION_MAIN);
                    launch.addCategory(Intent.CATEGORY_LAUNCHER);
                    launch.setClassName(app.activityInfo.packageName,
                                        app.activityInfo.name);
                    try {
                        startActivity(launch);
                    } catch (RuntimeException error) {
                        showUnavailable();
                    }
                }
            })
            .setNegativeButton("Close", null)
            .show();
    }

    private void showUnavailable() {
        Toast.makeText(this,
            "This function is not available on this build.",
            Toast.LENGTH_SHORT).show();
    }
}
