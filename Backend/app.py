import os
from flask import Flask, request, jsonify
from dotenv import load_dotenv
from supabase import create_client
from groq import Groq
from datetime import datetime, timedelta
from dateutil import parser

# Load environment variables
load_dotenv()

SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_SERVICE_KEY = os.getenv("SUPABASE_SERVICE_KEY")

supabase = create_client(SUPABASE_URL, SUPABASE_SERVICE_KEY)
groq_client = Groq(api_key=os.environ.get("GROQ_API_KEY"))

app = Flask(__name__)


def verify_jwt(token):
    try:
        user_response = supabase.auth.get_user(token)
        return user_response.user
    except Exception as e:
        print(f"Token verification failed: {e}")
        raise ValueError("Invalid token")


def generate_weekly_plan(user_id: str, skill_name: str):
    try:
        # Get specific skill for user
        skill_query = supabase.table("skill").select(
            "skill_name, goal_hours, progress_hours"
        ).eq("user_id", user_id).eq("skill_name", skill_name).execute()

        if not skill_query.data:
            return f"No skill data found for {skill_name}. Please check the skill name."

        skill = skill_query.data[0]

        # Fetch logs
        logs = supabase.table("skill_logs").select("date, hours").eq("user_id", user_id).execute()
        
        recent_logs = []
        today = datetime.today().date()
        two_weeks_ago = today - timedelta(days=14)

        for log in logs.data:
            log_date = parser.isoparse(log["date"]).date()
            if log_date >= two_weeks_ago:
                recent_logs.append({"date": log_date, "hours": log["hours"]})

        total_last_week = sum(
            log["hours"] for log in recent_logs if log["date"] >= today - timedelta(days=7)
        )
        total_prev_week = sum(
            log["hours"] for log in recent_logs if today - timedelta(days=14) <= log["date"] < today - timedelta(days=7)
        )

        prompt = f"""
        The user is learning {skill['skill_name']}.
        Their goal is {skill['goal_hours']} hours, and they have completed {skill['progress_hours']} hours so far.
        Last week they practiced {total_last_week} hours.
        The week before that they practiced {total_prev_week} hours.

        Based on this, create a simple weekly plan with:
         Suggested number of practice sessions
         Suggested session length
         Consistency motivation
         A motivational note in English

        Keep it short and friendly, 2–3 sentences max, don't use * .
        """

        response = groq_client.chat.completions.create(
            model="llama-3.1-8b-instant",
            messages=[{"role": "user", "content": prompt}],
        )

        return response.choices[0].message.content.strip()
        
    except Exception as e:
        print(f" ERROR in generate_weekly_plan: {e}")
        return f"Error generating plan: {str(e)}"


@app.route("/weekly_plan", methods=["POST"])
def weekly_plan():
    auth_header = request.headers.get("Authorization")
    if not auth_header or not auth_header.startswith("Bearer "):
        return jsonify({"error": "Missing or invalid Authorization header"}), 401

    token = auth_header.split(" ")[1]

    try:
        user = verify_jwt(token)
        if not user:
            return jsonify({"error": "Invalid or expired token"}), 401
    except ValueError as e:
        return jsonify({"error": str(e)}), 401

    data = request.get_json()
    skill_name = data.get("skill_name") if data else None

    if not skill_name:
        return jsonify({"error": "Missing skill_name in request body"}), 400

    plan = generate_weekly_plan(user.id, skill_name)
    return jsonify({"plan": plan})


if __name__ == "__main__":
    app.run(debug=True)
