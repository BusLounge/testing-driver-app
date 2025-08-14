# Quick Summary for Copilot

## **What We're Building:**
A server URL management system for 2 mobile apps (Driver + Passenger) that currently use 2 servers and will get a 3rd server soon.

## **Two Main Features:**

### **1. Developer Menu (Hidden)**
- Tap app version 7 times → opens secret developer menu
- Shows list of servers: Server 1, Server 2, Server 3, Custom URL
- Developers can instantly switch servers for testing
- Includes "Test Connection" button

### **2. Remote Configuration**
- Uses Firebase Remote Config (or similar)
- Allows changing server URLs remotely without app updates
- Can gradually move users between servers
- Has fallback/backup server logic

## **How They Work Together:**
```
Developer Override (if active) 
    ↓ (if not active)
Remote Configuration 
    ↓ (if fails)
Default Fallback Server
```

## **Key Benefits:**
- **For Developers:** Instant server switching during development/testing
- **For Production:** Change servers remotely, handle server failures automatically
- **For Users:** Seamless experience, no app updates needed for server changes

## **Main Components to Build:**
1. `ServerConfigManager` - handles server selection logic
2. `DeveloperMenu` - hidden UI for manual server switching  
3. `RemoteConfigService` - fetches server config from cloud
4. Modified API client that uses dynamic server URLs

**End Goal:** Apps can switch between 3 servers either manually (dev) or automatically (production) with proper fallbacks.