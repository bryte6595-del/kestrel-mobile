package org.kestrel.notes;

import android.app.Activity;
import android.os.Bundle;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

/**
 * Tiny offline notes pad for Android 2.3/API 10.
 * Notes stay in this app's private SharedPreferences; no network permission.
 */
public class NotesActivity extends Activity {
    private static final String PREFS = "kestrel_notes";
    private static final String BODY = "body";
    private EditText editor;
    private TextView status;
    private boolean changed;

    @Override
    public void onCreate(Bundle state) {
        super.onCreate(state);

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(10, 10, 10, 10);
        root.setBackgroundColor(0xff101820);

        TextView heading = new TextView(this);
        heading.setText("KESTREL NOTES");
        heading.setTextColor(Color.WHITE);
        heading.setTextSize(21);
        heading.setGravity(Gravity.CENTER);
        root.addView(heading, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 48));

        editor = new EditText(this);
        editor.setTextColor(Color.WHITE);
        editor.setHintTextColor(0xff9aaab2);
        editor.setHint("Write a note...");
        editor.setTextSize(17);
        editor.setGravity(Gravity.TOP | Gravity.LEFT);
        editor.setSingleLine(false);
        editor.setMinLines(8);
        editor.setBackgroundColor(0xff202d36);
        editor.setPadding(10, 10, 10, 10);
        root.addView(editor, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 0, 1.0f));

        status = new TextView(this);
        status.setTextColor(0xffb8d8df);
        status.setText("Saved locally");
        status.setGravity(Gravity.CENTER_VERTICAL);
        root.addView(status, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.FILL_PARENT, 32));

        LinearLayout actions = new LinearLayout(this);
        actions.setOrientation(LinearLayout.HORIZONTAL);

        Button save = new Button(this);
        save.setText("Save");
        save.setOnClickListener(new View.OnClickListener() {
            public void onClick(View view) {
                saveNote();
            }
        });
        actions.addView(save, new LinearLayout.LayoutParams(0, 52, 1.0f));

        Button clear = new Button(this);
        clear.setText("Clear");
        clear.setOnClickListener(new View.OnClickListener() {
            public void onClick(View view) {
                editor.setText("");
                saveNote();
            }
        });
        actions.addView(clear, new LinearLayout.LayoutParams(0, 52, 1.0f));
        root.addView(actions);

        setContentView(root);

        SharedPreferences prefs = getSharedPreferences(PREFS, MODE_PRIVATE);
        editor.setText(prefs.getString(BODY, ""));
        changed = false;
    }

    @Override
    protected void onPause() {
        saveNote();
        super.onPause();
    }

    private void saveNote() {
        if (editor == null) return;
        String body = editor.getText().toString();
        SharedPreferences.Editor prefs =
            getSharedPreferences(PREFS, MODE_PRIVATE).edit();
        prefs.putString(BODY, body);
        if (prefs.commit()) {
            changed = false;
            if (status != null) status.setText("Saved locally");
        } else {
            if (status != null) status.setText("Save failed");
            Toast.makeText(this, "Could not save note.", Toast.LENGTH_SHORT).show();
        }
    }
}
