# 🤖 LogicLens AI

Welcome to **LogicLens AI**! This app helps you solve math problems using cool AI technology and "Bar Models" (like blocks). It has two parts: a **Frontend** (the app you see) and a **Backend** (the brain that talks to AI).

---

## 🍼 Baby Guide: How to Setup the Project

Follow these steps exactly, and you'll have the app running in no time!

### 👶 Step 0: Install the "Toys" (Tools)
Before we start, you need to download three things on your computer:
1.  **Flutter**: This makes the app. [Download here](https://docs.flutter.dev/get-started/install).
2.  **Node.js**: This runs the "brain" (backend). [Download here](https://nodejs.org/).
3.  **VS Code**: This is where you look at the code. [Download here](https://code.visualstudio.com/).

---

### 📥 Step 1: Get the Code
If you haven't already, download this project from GitHub:
1.  Click the green **Code** button at the top of this page.
2.  Click **Download ZIP**.
3.  Unzip it on your computer (put it in a folder like `Documents`).

---

### 🧠 Step 2: Wake up the Brain (Backend)
The brain needs to talk to the AI. Here is how to set it up:
1.  Open **VS Code**.
2.  Click `File` -> `Open Folder` and pick the `backend` folder inside this project.
3.  Open the **Terminal** in VS Code (Press `` Ctrl + ` `` or go to `Terminal` -> `New Terminal`).
4.  Type this and press Enter:
    ```bash
    npm install
    ```
    *(This downloads all the "brain parts" needed.)*
5.  **Important!** Look for a file called `.env.example`.
    - Rename it to just `.env`.
    - Open it and put your secret keys (Gemini and OpenAI) where it says `YOUR_KEY_HERE`.
6.  Now, start the brain by typing:
    ```bash
    npm start
    ```
    *(If you see "Server running", the brain is awake!)*

---

### 📱 Step 3: Start the App (Frontend)
Now let's see the app!
1.  Open a **new** window in VS Code.
2.  Open the **root folder** (the main folder of the project, not just the backend).
3.  Open the **Terminal**.
4.  Type this and press Enter:
    ```bash
    flutter pub get
    ```
5.  Make sure your phone is plugged in or you have an emulator open.
6.  Type this to run:
    ```bash
    flutter run
    ```

---

## 🛠 Troubleshooting (If things break)
- **"Command not found"**: This means you didn't install Flutter or Node.js correctly. Go back to Step 0!
- **"API Key Error"**: Make sure you renamed `.env.example` to `.env` and put your keys in.
- **"No device found"**: Make sure your phone is connected and "USB Debugging" is on.

---

## 🌟 What's inside?
- `lib/`: The Flutter code for the app screens.
- `backend/`: The Node.js server that handles AI logic.
- `assets/`: Images and animations.

Have fun solving math! 🚀
