# Student Risk Early Warning (CS 105 Final Project)

A mobile app that estimates whether a student is at risk of failing a course,
using information available after the first grading period.

> For educational purposes only. Not for real decisions.

**Status:** in progress. The API currently returns a dummy prediction.

## Parts
| Folder | Contents |
|---|---|
| `dataset/` | UCI Student Performance data (Portuguese course) and its data dictionary |
| `notebooks/` | Google Colab notebook: EDA, preprocessing, models, evaluation |
| `backend/` | FastAPI prediction API, hosted on Render |
| `mobile/` | Flutter app |
| `docs/` | Proposal, report and video script |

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
The app uses a mock response by default. To use an API:
```
flutter run --dart-define=API_URL=http://127.0.0.1:8000
```

## Team
| Member | Role |
|---|---|
| Trexan Sanico | Project Lead, Evaluation |
| Mary Coolen Nandin | EDA, Documentation and Video |
| Czharina Mae Jacildo | Data Engineering |
| Cassandra Jielin Rocillo | Machine Learning |
| Marvin Luiz Palabrica | Backend |
| Luzie Ann Freires | Flutter |

## Dataset
Cortez, P. (2008). *Student Performance* [Data set]. UCI Machine Learning Repository.
https://doi.org/10.24432/C5TG7T
