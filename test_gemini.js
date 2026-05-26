const apiKey = "DUMMY"; // O usuário precisaria colocar a chave aqui para testar localmente.
const urls = [
    `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${apiKey}`,
    `https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent?key=${apiKey}`,
    `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${apiKey}`
];

async function test(url) {
    console.log(`Testing ${url}...`);
    try {
        const res = await fetch(url, {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({contents: [{parts:[{text:"hi"}]}]})
        });
        const data = await res.json();
        console.log(`Result:`, data.error ? data.error.message : "Success");
    } catch (e) {
        console.log(`Error:`, e.message);
    }
}

async function run() {
    for (const url of urls) {
        await test(url);
    }
}
run();
