from flask import Flask, request, jsonify
from flask_cors import CORS
from together import Together

app = Flask(__name__)
CORS(app)  # enable for all routes

client = Together(api_key="4149ffc4008a47ca5899d08c5d1cae33239aa98f78f1050103def2ed2bb52b33")  # or use env var

@app.route("/api/chat", methods=["POST"])
def chat():
    try:
        data = request.get_json()
        message = data.get("message", "")

        if not message:
            return jsonify({"success": False, "message": "No message provided"}), 400

        response = client.chat.completions.create(
            model="deepseek-ai/DeepSeek-V3",
            messages=[
                {"role": "user", "content": message}
            ]
        )

        reply = response.choices[0].message.content.strip()
        return jsonify({"success": True, "response": reply})

    except Exception as e:
        return jsonify({"success": False, "message": str(e)}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5001, debug=True)

