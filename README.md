# Student Risk Early Warning (CS 105 Final Project)

A mobile app that estimates whether a student is at risk of failing a course,
using information available after the first grading period.

> For educational purposes only. Not for real decisions.

**Android app:** [download the APK](https://github.com/rocillo-c/cs105-student-early-warning/releases/tag/v1.0.0) (Android 7.0 or newer)

**Live API:** https://student-risk-api-bio0.onrender.com ([health check](https://student-risk-api-bio0.onrender.com/health), [interactive docs](https://student-risk-api-bio0.onrender.com/docs)).
The free server sleeps when unused, so the first request can take about a minute.

## Parts
| Folder | Contents |
|---|---|
| `dataset/` | UCI Student Performance data (Portuguese course) and its data dictionary |
| `notebooks/` | Google Colab notebook: EDA, preprocessing, models, evaluation |
| `backend/` | FastAPI prediction API, hosted on Render |
| `mobile/` | Flutter app |

## Results
Final model: calibrated Logistic Regression, tested once on 130 unseen students.

| | Recall (at risk) | Precision (at risk) | Macro F1 | ROC-AUC | Accuracy |
|---|---|---|---|---|---|
| Our model | 0.900 | 0.450 | 0.740 | 0.900 | 0.815 |
| Rule: first period grade below 10 | 0.850 | 0.447 | 0.734 | – | 0.815 |
| Always predict a pass | 0.000 | 0.000 | 0.458 | – | 0.846 |

The model found 18 of 20 at-risk students, with 22 false alarms. The first period grade
carries most of the signal, so the simple rule performs almost as well.

The data is from secondary school students in Portugal. The model has not been tested on
Filipino or college students.

## Run the notebook
Open `notebooks/student_risk.ipynb` in Google Colab, choose **Runtime > Run all**, and
upload `dataset/student-por.csv` when asked.

## Run the API
```
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload
```
Open http://127.0.0.1:8000/docs to try it.

## Run the app
```
cd mobile
flutter pub get
flutter run
```
The app uses the live API by default. To use the API on your own computer (in Chrome):
```
flutter run -d chrome --dart-define=API_URL=http://127.0.0.1:8000
```
Run the tests with sample data:
```
flutter test --dart-define=USE_MOCK=true
```
Build the APK (saved in `build/app/outputs/flutter-apk/`):
```
flutter build apk --release
```

## Team
| Member | Role |
|---|---|
| Trexan Sanico | Project Lead, Evaluation |
| Mary Coolen Nandin | EDA, Documentation |
| Czharina Mae Jacildo | Data Engineering |
| Cassandra Jielin Rocillo | Machine Learning |
| Marvin Luiz Palabrica | Backend, Video Editing |
| Luzie Ann Freires | Flutter |

## Dataset
Cortez, P. (2008). *Student Performance* [Data set]. UCI Machine Learning Repository.
https://doi.org/10.24432/C5TG7T
