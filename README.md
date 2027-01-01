# EI Navigator Voice: Find Early Intervention Clinics by Talking

**English** | [中文](README.zh-TW.md)

> A web app that lets parents in Taiwan describe a worry about their child's development out loud, in Chinese, and learn which kind of early intervention may help and which clinics have the shortest wait.

## Demo Video

<!-- TODO: replace both VIDEO_IDs and the length -->
[![Watch the demo video](https://img.youtube.com/vi/VIDEO_ID/hqdefault.jpg)](https://www.youtube.com/watch?v=VIDEO_ID)

The voice that reads the answers is synthetic (edge-tts).

## Screenshots

![Home page: the clinic list, with the waiting time in weeks as the largest number](images/home.png)

*Home page. The big number on the left of each clinic is the waiting time in weeks.*

![The assistant is listening to the parent](images/listening.png)

*Voice input. The red button grows with the speaker's volume, and the question is sent after a short pause.*

![Clinic details](images/clinic.png)

*Clinic details, with the reason it is recommended.*

![A spoken correction, the answer, and a clinic card](images/answer.png)

*A real spoken turn. The parent corrects the app by voice ("No, it is Lingya District..."), and the app answers again with a clinic card and a read-aloud button.*

## 1. The Problem and Who It Is For

| | |
|---|---|
| The situation | A parent notices that a child talks late, falls often, or avoids other people, and wants to know what to do next. |
| Who uses it | Parents and caregivers of young children, on a phone or a computer. The demo covers Kaohsiung City. |
| The problem today | Parents may not know the difference between speech, occupational and physical therapy, and have to compare clinics one by one. Typing a long description is hard while looking after a child. |
| My goal | Go from one spoken sentence to a suggested type of therapy and up to three matching clinics, without filling in a form. |
| Its strengths | It understands everyday descriptions, searches the clinic list instead of making up names, shows clinics as cards, and can read the answer aloud. |

This app does not diagnose. For urgent signs, the assistant is told to send parents to a hospital or to call 119.

## 2. What It Does

- Listens to a spoken question in Chinese and sends it after a short pause.
- Suggests a type of therapy from the parent's own words.
- Searches the clinic list by district, therapy type, subsidy, waiting time, rating or distance.
- Shows up to three clinics as cards with the reason, phone number and a map link.
- Reads an answer aloud when the parent presses the read-aloud button, and stops with one tap.
- Also works without AI: filters, favourites and a checklist helper.

## 3. How It Works

### System architecture

![System architecture](images/architecture.png)

The web page records the microphone, turns the sound into a 16 kHz WAV file and sends it to a Flask server. The server asks Gemini to write down the speech, and the page sends that text to Gemini again as a chat message. Gemini can call three tools that run in the page: `search_clinics`, `show_clinics` and `apply_filters`. When the parent presses the read-aloud button, the answer goes to edge-tts, which returns the spoken reply. The API key stays on the server.

### Technologies and frameworks

| | What I used |
|---|---|
| Language | Python 3.10+, JavaScript, HTML, CSS |
| Speech models and APIs | Speech-to-text: Gemini audio input. Text-to-speech: edge-tts (`zh-TW-HsiaoChenNeural`), with the browser's own voice as a backup |
| LLM, agent or RAG | Gemini (default `gemini-3.5-flash-lite`) with tool calling, through its OpenAI-compatible API |
| User interface | My own responsive web page, without a front-end framework |
| Other libraries and tools | Flask, Requests, Web Audio API |
| Where it runs | My laptop |

### The hardest part

The app has to know when a parent has finished speaking, and rooms with children are noisy. A fixed volume limit does not suit both quiet and noisy rooms. So the page keeps measuring the quietest sound it has heard and sets the limit from that. After 1.5 seconds below the limit, it stops and sends the recording. If it never hears a voice, it sends nothing, which avoids made-up text from silent audio.

A second problem was that the free AI service is sometimes busy. The server then moves to backup models, and remembers for 10 minutes which chat model worked.

The first version was also too slow: 14 to 27 seconds from sending the recording to having the spoken answer ready. To shorten this, one tool call now searches and shows the clinics, spoken questions get answers of at most two sentences, and read-aloud plays the first sentence while the rest is still being made.

## 4. Results

- **What works well**: in my test, six spoken questions about clinics all got an answer. Each one went through speech-to-text, a clinic search and a written reply. When one answer was not what I asked for, I corrected it by voice and the next answer was right.
- **What does not work yet, and why**: The clinics are demo data, not real ones. The microphone needs `localhost` or https, so voice does not work on a phone over plain Wi-Fi http. Speech-to-text sometimes mishears similar sounds: "等候最短" (shortest wait) was once written as "等候這段", although the answer was still right. Very short recordings of 2 to 4 seconds sometimes come back with no text, and then the app asks the parent to say it again.
- **Speed**: about 9 s on average from the end of speech to the first words of the answer on screen (6.5 to 11.3 s, six questions that needed a clinic search). This includes the 1.5 s pause that tells the app the parent has finished.
- **What I would add next**: real clinic data from a public source, an https deployment for phones, and a hands-free mode that listens again after each answer

## 5. How to Run It

1. Install the packages: `pip install -r requirements.txt`
2. Copy `.env.example` to `.env` and put your own [Google AI Studio](https://aistudio.google.com) key in it. **Never upload `.env`.**
3. Run `python server.py`, then open <http://localhost:8000>.

On Windows you can double-click `啟動.bat`, which does all three steps. You need a microphone and an internet connection. Voice input only works on `localhost` or an https address.

Recordings are sent to Gemini for speech-to-text. The app does not save them, and its log keeps only times and lengths. Please test with made-up cases.

## 6. AI Tools Used

- Claude: helped with the code, the interface design, the tests, this README and the video script.
<!-- TODO: add any other AI tools you used -->

## 7. References and Credits

- **Documentation**: [Gemini API: OpenAI compatibility](https://ai.google.dev/gemini-api/docs/openai), [Flask](https://flask.palletsprojects.com/), [Web Audio API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API)
- **Models and services**: [Gemini](https://ai.google.dev/), [edge-tts](https://github.com/rany2/edge-tts)
- **Data**: clinic names, phone numbers, ratings and waiting times are made up for this demo
- **Voices**: my own voice for the questions; synthetic voice from edge-tts for the answers
- **Fonts**: [LXGW WenKai TC](https://github.com/lxgw/LxgwWenkaiTC) and [Noto Sans TC](https://fonts.google.com/noto/specimen/Noto+Sans+TC), both under the SIL Open Font License
- **Images and icons**: screenshots of this app; icons and the architecture diagram were drawn as SVG with help from Claude
