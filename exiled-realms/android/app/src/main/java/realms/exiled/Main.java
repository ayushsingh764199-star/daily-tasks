package realms.exiled;

import android.app.Activity;
import android.os.Bundle;
import android.view.Display;
import android.view.View;
import android.view.WindowManager;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import androidx.webkit.WebViewAssetLoader;

/** Shows the game that ships inside the app. It asks for no permissions and never goes online. */
public class Main extends Activity {
  private static final String HOME = "https://appassets.androidplatform.net/index.html";
  private WebView web;

  @Override protected void onCreate(Bundle state) {
    super.onCreate(state);
    getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
    fastest();
    web = new WebView(this);
    web.setBackgroundColor(0xff0b0d11);
    WebSettings s = web.getSettings();
    s.setJavaScriptEnabled(true);
    s.setDomStorageEnabled(true);
    s.setMediaPlaybackRequiresUserGesture(false);
    s.setAllowFileAccess(false);
    s.setAllowContentAccess(false);
    s.setSupportZoom(false);
    s.setTextZoom(100);
    final WebViewAssetLoader files = new WebViewAssetLoader.Builder().addPathHandler("/", new WebViewAssetLoader.AssetsPathHandler(this)).build();
    web.setWebViewClient(new WebViewClient() {
      @Override public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
        WebResourceResponse a = files.shouldInterceptRequest(r.getUrl());
        if (a != null && r.getUrl().getPath() != null && r.getUrl().getPath().endsWith(".js")) a.setMimeType("text/javascript");
        return a;
      }
      @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) { return !r.getUrl().toString().startsWith("https://appassets.androidplatform.net/"); }
    });
    setContentView(web);
    web.loadUrl(HOME);
  }

  /** Ask for the screen's fastest refresh rate at the size it already uses. */
  private void fastest() {
    Display d = getWindowManager().getDefaultDisplay();
    Display.Mode now = d.getMode(), best = now;
    for (Display.Mode m : d.getSupportedModes()) if (m.getPhysicalWidth() == now.getPhysicalWidth() && m.getRefreshRate() > best.getRefreshRate()) best = m;
    WindowManager.LayoutParams p = getWindow().getAttributes();
    p.preferredDisplayModeId = best.getModeId();
    getWindow().setAttributes(p);
  }

  @Override public void onWindowFocusChanged(boolean on) {
    super.onWindowFocusChanged(on);
    if (on) getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
  }
  @Override protected void onPause() { super.onPause(); web.onPause(); }
  @Override protected void onResume() { super.onResume(); web.onResume(); }
  @Override protected void onDestroy() { web.destroy(); super.onDestroy(); }
  @Override public void onBackPressed() { web.evaluateJavascript("document.body.dispatchEvent(new KeyboardEvent('keydown',{code:'Escape',bubbles:true}))", null); }
}
