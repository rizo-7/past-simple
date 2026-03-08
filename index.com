<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Past Simple: Regular Verbs Quiz</title>
    <style>
        :root {
            --primary: #4a90e2;
            --success: #2ecc71;
            --danger: #e74c3c;
            --dark: #2c3e50;
            --bg: #f4f7f6;
        }

        body {
            font-family: -apple-system, sans-serif;
            background-color: var(--bg);
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
            padding: 20px;
        }

        #quiz-card {
            background: white;
            width: 100%;
            max-width: 500px;
            padding: 30px;
            border-radius: 20px;
            box-shadow: 0 15px 35px rgba(0,0,0,0.1);
            text-align: center;
            transition: background 0.3s ease;
        }

        .flash-correct { background-color: #d4edda !important; border: 2px solid var(--success); }
        .flash-wrong { background-color: #f8d7da !important; border: 2px solid var(--danger); }

        #progress-container {
            width: 100%;
            height: 12px;
            background: #eee;
            border-radius: 6px;
            margin-bottom: 25px;
            overflow: hidden;
        }

        #progress-bar {
            width: 100%;
            height: 100%;
            background: var(--primary);
            transition: width 0.1s linear;
        }

        .sentence {
            font-size: 1.4rem;
            margin-bottom: 20px;
            line-height: 1.6;
        }

        .verb-hint {
            color: var(--primary);
            font-weight: bold;
            text-transform: uppercase;
        }

        input[type="text"] {
            width: 100%;
            padding: 15px;
            font-size: 1.2rem;
            border: 2px solid #ddd;
            border-radius: 10px;
            margin-bottom: 20px;
            box-sizing: border-box;
            outline: none;
            text-align: center;
        }

        button {
            width: 100%;
            padding: 20px;
            font-size: 1.2rem;
            font-weight: bold;
            border: none;
            border-radius: 12px;
            background: var(--dark);
            color: white;
            cursor: pointer;
            -webkit-tap-highlight-color: transparent;
        }

        button:active { transform: scale(0.98); }

        .hidden { display: none; }
        
        #stats { margin-bottom: 10px; font-weight: bold; color: #7f8c8d; }
    </style>
</head>
<body>

<div id="quiz-card">
    <div id="game-ui">
        <div id="progress-container"><div id="progress-bar"></div></div>
        <div id="stats">Question <span id="q-num">1</span>/20</div>
        <div class="sentence" id="sentence-display">Loading...</div>
        
        <input type="text" id="user-input" 
               placeholder="Type the past form..." 
               autocomplete="off" 
               autocorrect="off" 
               spellcheck="false">
               
        <button id="submit-btn">SUBMIT ANSWER</button>
    </div>

    <div id="result-ui" class="hidden">
        <h1>Quiz Finished!</h1>
        <p style="font-size: 2rem; margin: 10px 0;" id="score-text"></p>
        <p style="font-size: 1.2rem; color: var(--primary);" id="percent-text"></p>
        <button id="restart-btn" style="margin-top: 20px; background: var(--primary);">Restart Quiz</button>
    </div>
</div>

<script>
    const questions = [
        { s: "Yesterday, I ________ (play) tennis.", a: "played" },
        { s: "She ________ (watch) a movie last night.", a: "watched" },
        { s: "They ________ (clean) the house on Sunday.", a: "cleaned" },
        { s: "He ________ (cook) a delicious dinner.", a: "cooked" },
        { s: "We ________ (visit) our grandparents.", a: "visited" },
        { s: "The cat ________ (jump) over the fence.", a: "jumped" },
        { s: "It ________ (rain) a lot yesterday.", a: "rained" },
        { s: "The students ________ (listen) to the teacher.", a: "listened" },
        { s: "I ________ (brush) my teeth this morning.", a: "brushed" },
        { s: "She ________ (dance) at the party.", a: "danced" },
        { s: "He ________ (laugh) at the joke.", a: "laughed" },
        { s: "They ________ (walk) to school.", a: "walked" },
        { s: "We ________ (help) the old lady.", a: "helped" },
        { s: "I ________ (wait) for the bus for 10 minutes.", a: "waited" },
        { s: "She ________ (open) the window.", a: "opened" },
        { s: "He ________ (finish) his homework.", a: "finished" },
        { s: "They ________ (talk) on the phone.", a: "talked" },
        { s: "The baby ________ (cry) earlier.", a: "cried" }, // Spelling rule check
        { s: "We ________ (stop) at the red light.", a: "stopped" }, // Spelling rule check
        { s: "He ________ (fix) his bike.", a: "fixed" }
    ];

    let currentIdx = 0;
    let score = 0;
    let timer;
    let timeLeft = 45;
    let isLocked = false;

    const card = document.getElementById('quiz-card');
    const input = document.getElementById('user-input');
    const submitBtn = document.getElementById('submit-btn');
    const sentenceDisplay = document.getElementById('sentence-display');

    function startQuiz() {
        currentIdx = 0;
        score = 0;
        document.getElementById('game-ui').classList.remove('hidden');
        document.getElementById('result-ui').classList.add('hidden');
        showQuestion();
    }

    function showQuestion() {
        if (currentIdx >= questions.length) return showResults();
        
        isLocked = false;
        timeLeft = 45;
        card.className = '';
        input.value = '';
        input.disabled = false;
        
        document.getElementById('q-num').innerText = currentIdx + 1;
        sentenceDisplay.innerHTML = questions[currentIdx].s;
        
        input.focus();
        startTimer();
    }

    function startTimer() {
        clearInterval(timer);
        timer = setInterval(() => {
            timeLeft -= 0.1;
            document.getElementById('progress-bar').style.width = (timeLeft / 45) * 100 + "%";
            if (timeLeft <= 0) handleSubmission();
        }, 100);
    }

    function handleSubmission() {
        if (isLocked) return;
        isLocked = true;
        clearInterval(timer);
        input.disabled = true;

        const userAns = input.value.trim().toLowerCase();
        const correctAns = questions[currentIdx].a.trim().toLowerCase();

        if (userAns === correctAns) {
            score++;
            card.classList.add('flash-correct');
        } else {
            card.classList.add('flash-wrong');
            // Show correct answer briefly
            sentenceDisplay.innerHTML = `Incorrect! Answer: <b>${questions[currentIdx].a}</b>`;
        }

        setTimeout(() => {
            currentIdx++;
            showQuestion();
        }, 1200);
    }

    function showResults() {
        document.getElementById('game-ui').classList.add('hidden');
        document.getElementById('result-ui').classList.remove('hidden');
        document.getElementById('score-text').innerText = `${score} / ${questions.length}`;
        const pct = Math.round((score / questions.length) * 100);
        document.getElementById('percent-text').innerText = `${pct}% Correct`;
    }

    // Standard Event Listeners
    submitBtn.addEventListener('click', handleSubmission);
    
    input.addEventListener('keypress', (e) => {
        if (e.key === 'Enter') handleSubmission();
    });

    document.getElementById('restart-btn').addEventListener('click', startQuiz);

    startQuiz();
</script>

</body>
</html>
