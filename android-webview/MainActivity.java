package com.durgamaa.temple;

import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Bundle;
import android.util.Log;
import android.webkit.*;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;

/**
 * MainActivity for DurgaMaa Temple App (Java Version)
 * Displays React web app in WebView with proper configuration for Google Maps
 */
public class MainActivity extends AppCompatActivity {

    private static final String TAG = "DurgaMaaWebView";
    private WebView webView;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        webView = findViewById(R.id.webView);
        setupWebView();
        
        // Load your React app URL
        // For local development: http://10.0.2.2:3001 (Android emulator)
        // For production: https://yourdomain.com
        webView.loadUrl("http://10.0.2.2:3001");
    }

    private void setupWebView() {
        WebSettings settings = webView.getSettings();
        
        // Enable JavaScript (required for React)
        settings.setJavaScriptEnabled(true);
        
        // Enable DOM Storage (required for React)
        settings.setDomStorageEnabled(true);
        
        // Enable localStorage
        settings.setDatabaseEnabled(true);
        
        // Enable local storage
        settings.setDatabaseEnabled(true);
        
        // Allow file access
        settings.setAllowFileAccess(true);
        
        // Enable zoom controls (optional)
        settings.setBuiltInZoomControls(true);
        settings.setDisplayZoomControls(false);
        
        // Support multiple windows
        settings.setSupportMultipleWindows(true);
        
        // Enable geolocation (if needed for maps)
        settings.setGeolocationEnabled(true);
        
        // Set cache mode
        settings.setCacheMode(WebSettings.LOAD_DEFAULT);
        
        // Mixed content mode (allows HTTPS to load HTTP iframe if needed)
        // Use MIXED_CONTENT_ALWAYS_ALLOW to ensure Google Maps iframe loads properly
        settings.setMixedContentMode(WebSettings.MIXED_CONTENT_ALWAYS_ALLOW);
        
        // User agent (adds "wv" to identify as WebView)
        String userAgent = settings.getUserAgentString();
        settings.setUserAgentString(userAgent + " wv");

        // Set WebViewClient to handle navigation
        webView.setWebViewClient(new CustomWebViewClient());
        
        // Set WebChromeClient for better functionality
        webView.setWebChromeClient(new WebChromeClient() {
            @Override
            public void onGeolocationPermissionsShowPrompt(String origin, 
                    GeolocationPermissions.Callback callback) {
                // Grant geolocation permissions for maps
                callback.invoke(origin, true, false);
            }
            
            @Override
            public boolean onConsoleMessage(ConsoleMessage consoleMessage) {
                Log.d(TAG, consoleMessage.message() + " -- From line " +
                        consoleMessage.lineNumber() + " of " + consoleMessage.sourceId());
                return true;
            }
        });
    }

    /**
     * Custom WebViewClient to handle URL loading and external links
     */
    private class CustomWebViewClient extends WebViewClient {

        @Override
        public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
            String url = request.getUrl().toString();

            // Handle UPI payment links - upi://pay and app-specific schemes
            if (url.startsWith("upi://pay") || 
                url.startsWith("phonepe://") ||
                url.startsWith("tez://") ||
                url.startsWith("paytmmp://") ||
                url.startsWith("bhim://")) {
                handleUpiPayment(url);
                return true;
            }

            // Handle intent:// URLs (Google Maps app, etc.)
            if (url.startsWith("intent://")) {
                handleIntentUrl(url);
                return true;
            }
            
            // Handle Google Maps URLs - if host contains "google.com" and path contains "/maps"
            Uri mapsUri = Uri.parse(url);
            String host = mapsUri.getHost();
            String path = mapsUri.getPath();
            String query = mapsUri.getQuery();
            
            // Check for Google Maps URLs (including query parameter "q=" for location)
            if (host != null && host.contains("google.com") && 
                ((path != null && path.contains("/maps")) || 
                 (query != null && query.contains("q=")))) {
                openGoogleMaps(url);
                return true;
            }
            
            // Handle other external URLs
            if (url.startsWith("http://") || url.startsWith("https://")) {
                Uri httpUri = Uri.parse(url);
                String yourDomain = "yourdomain.com"; // Change this
                boolean isLocalDev = url.contains("localhost") || url.contains("10.0.2.2");
                
                if ((httpUri.getHost() != null && httpUri.getHost().contains(yourDomain)) || isLocalDev) {
                    // Load in WebView
                    view.loadUrl(url);
                } else {
                    // Open in external browser
                    openInExternalBrowser(url);
                }
                return true;
            }
            
            // Handle other schemes (tel:, mailto:, etc.)
            try {
                Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
                startActivity(intent);
                return true;
            } catch (ActivityNotFoundException e) {
                Toast.makeText(MainActivity.this, 
                    "No app found to handle this action", 
                    Toast.LENGTH_SHORT).show();
                return false;
            }
        }

        @Override
        public void onReceivedError(WebView view, WebResourceRequest request, 
                WebResourceError error) {
            super.onReceivedError(view, request, error);
            Log.e(TAG, "Error loading: " + request.getUrl() + ", Error: " + error.getDescription());
        }
    }

    /**
     * Handle UPI payment links
     * Opens UPI deep links in external apps (Google Pay, PhonePe, Paytm, etc.)
     */
    private void handleUpiPayment(String upiUrl) {
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(upiUrl));
            
            // Check if any UPI app is available
            if (intent.resolveActivity(getPackageManager()) != null) {
                startActivity(intent);
            } else {
                // No UPI app found - show Toast message
                Toast.makeText(this, 
                    "UPI app not found. Please install Google Pay/PhonePe/Paytm or use QR scan.", 
                    Toast.LENGTH_LONG).show();
            }
        } catch (ActivityNotFoundException e) {
            Log.e(TAG, "No UPI app found for: " + upiUrl, e);
            Toast.makeText(this, 
                "UPI app not found. Please install Google Pay/PhonePe/Paytm or use QR scan.", 
                Toast.LENGTH_LONG).show();
        } catch (Exception e) {
            Log.e(TAG, "Error opening UPI payment: " + upiUrl, e);
            Toast.makeText(this, 
                "Unable to open UPI app. Please use QR code or copy UPI ID.", 
                Toast.LENGTH_LONG).show();
        }
    }


    /**
     * Handle intent:// URLs for opening Google Maps app
     * Parse intent, try startActivity, fallback to browser URL if available
     */
    private void handleIntentUrl(String intentUrl) {
        try {
            Intent intent = Intent.parseUri(intentUrl, Intent.URI_INTENT_SCHEME);
            
            // Try to start activity with the intent
            try {
                if (intent.resolveActivity(getPackageManager()) != null) {
                    startActivity(intent);
                    return;
                }
            } catch (ActivityNotFoundException e) {
                Log.d(TAG, "Intent activity not found, trying fallback");
            }
            
            // Fallback: Extract the scheme URL from intent and open in browser
            // Intent URLs for Google Maps typically have scheme=https in the URL
            // Extract the actual URL from the intent
            Uri intentUri = Uri.parse(intentUrl);
            String scheme = intentUri.getSchemeSpecificPart();
            
            // Try to extract https:// URL from the intent
            if (scheme != null && scheme.contains("maps.google.com")) {
                // Extract the query part
                int queryStart = scheme.indexOf("?");
                if (queryStart > 0) {
                    String query = scheme.substring(queryStart);
                    String fallbackUrl = "https://maps.google.com" + query;
                    openInExternalBrowser(fallbackUrl);
                    return;
                }
            }
            
            // Fallback: try browser URL if available in intent extras
            String fallbackUrl = intent.getStringExtra("browser_fallback_url");
            if (fallbackUrl != null && !fallbackUrl.isEmpty()) {
                openInExternalBrowser(fallbackUrl);
            } else {
                // Try to construct a fallback URL from the intent
                // For Google Maps intents, we can extract the location query
                if (intentUrl.contains("maps.google.com")) {
                    // Extract query parameter
                    int qIndex = intentUrl.indexOf("q=");
                    if (qIndex > 0) {
                        int endIndex = intentUrl.indexOf("#", qIndex);
                        if (endIndex < 0) endIndex = intentUrl.length();
                        String locationQuery = intentUrl.substring(qIndex + 2, endIndex);
                        String mapsUrl = "https://www.google.com/maps?q=" + locationQuery;
                        openInExternalBrowser(mapsUrl);
                        return;
                    }
                }
                
                // No fallback URL available, show error
                Toast.makeText(this, 
                    "Google Maps app not found. Please install Google Maps or use browser.", 
                    Toast.LENGTH_LONG).show();
            }
        } catch (Exception e) {
            Log.e(TAG, "Error parsing intent URL: " + intentUrl, e);
            // Try to extract a fallback URL from the intent string
            try {
                if (intentUrl.contains("maps.google.com")) {
                    int qIndex = intentUrl.indexOf("q=");
                    if (qIndex > 0) {
                        int endIndex = intentUrl.indexOf("#", qIndex);
                        if (endIndex < 0) endIndex = intentUrl.length();
                        String locationQuery = intentUrl.substring(qIndex + 2, endIndex);
                        String mapsUrl = "https://www.google.com/maps?q=" + locationQuery;
                        openInExternalBrowser(mapsUrl);
                        return;
                    }
                }
            } catch (Exception ex) {
                Log.e(TAG, "Error extracting fallback URL", ex);
            }
            Toast.makeText(this, "Unable to open the requested app", Toast.LENGTH_SHORT).show();
        }
    }

    /**
     * Open Google Maps with the given URL
     * Tries to open in Google Maps app, falls back to browser
     */
    private void openGoogleMaps(String url) {
        try {
            // First, try to open in Google Maps app
            Intent mapsIntent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
            mapsIntent.setPackage("com.google.android.apps.maps");
            
            if (isPackageInstalled("com.google.android.apps.maps")) {
                try {
                    startActivity(mapsIntent);
                    return;
                } catch (ActivityNotFoundException e) {
                    Log.d(TAG, "Google Maps app not available, trying browser");
                }
            }
            
            // Fallback: open in external browser
            openInExternalBrowser(url);
        } catch (Exception e) {
            Log.e(TAG, "Error opening Google Maps: " + url, e);
            // Final fallback: open in browser
            openInExternalBrowser(url);
        }
    }

    /**
     * Open URL in external browser
     */
    private void openInExternalBrowser(String url) {
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
            startActivity(intent);
        } catch (ActivityNotFoundException e) {
            Toast.makeText(this, "No browser found", Toast.LENGTH_SHORT).show();
        }
    }

    /**
     * Check if a package is installed
     */
    private boolean isPackageInstalled(String packageName) {
        try {
            getPackageManager().getPackageInfo(packageName, 0);
            return true;
        } catch (PackageManager.NameNotFoundException e) {
            return false;
        }
    }

    @Override
    public void onBackPressed() {
        if (webView.canGoBack()) {
            webView.goBack();
        } else {
            super.onBackPressed();
        }
    }

    @Override
    protected void onDestroy() {
        webView.destroy();
        super.onDestroy();
    }
}

