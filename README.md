# GreenSteps 🌱

GreenSteps is a Flutter-based mobile application that promotes eco-friendly transportation by tracking travel activity, estimating CO₂ impact, and rewarding sustainable travel choices with eco-points.

## 📱 Features

- 🚶 Automatic travel-mode detection using GPS
- 🌍 CO₂ saved/consumed tracking
- ⭐ Eco-points for sustainable travel
- 👣 Footstep counting and distance tracking
- 📊 Activity history
- 💡 Personalized eco-friendly tips
- 👤 Multiple user profiles
- 💾 Local data storage

## 🛠️ Tech Stack

- **Flutter**
- **Dart**
- **Geolocator** – GPS and location tracking
- **SharedPreferences** – Local data storage
- **Permission Handler** – Runtime permissions

## ⚙️ How It Works

GreenSteps uses smartphone GPS data to identify the user's movement based on speed:

| Speed | Activity |
|---|---|
| < 1 km/h | Stationary |
| 1–6 km/h | Walking |
| 6–60 km/h | Public Transport |
| > 60 km/h | Vehicle |

The application tracks travel distance and calculates eco-points and CO₂ impact based on the detected activity.

## ⭐ Eco-Points

Eco-points are calculated based on sustainable travel:

**Points = (Walking Distance × 10) + (Public Transport Distance × 3)**

This encourages users to choose more environmentally friendly transportation options.

## 🌱 CO₂ Tracking

The application estimates CO₂ savings from sustainable transportation and tracks the environmental impact of travel activity.


Screenshots:

<img width="800" height="1244" alt="1" src="https://github.com/user-attachments/assets/d5faa6a1-758a-4614-92f2-0405a79d4e8c" />
<img width="800" height="1244" alt="2" src="https://github.com/user-attachments/assets/7e8d82c2-3ab2-4637-9cba-cd020948feb8" />
<img width="800" height="1244" alt="3" src="https://github.com/user-attachments/assets/2db1414c-9032-458c-ada2-c27716e04432" />


## 📂 Project Structure

```text
lib/
 └── main.dart





