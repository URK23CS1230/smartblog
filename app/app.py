from flask import Flask, render_template, request, redirect, url_for
import json, os, datetime

app = Flask(__name__)
DATA_FILE = os.path.join(os.path.dirname(__file__), "posts.json")

def load_posts():
    if not os.path.exists(DATA_FILE):
        return []
    with open(DATA_FILE) as f:
        return json.load(f)

def save_posts(posts):
    with open(DATA_FILE, "w") as f:
        json.dump(posts, f, indent=2)

@app.route("/")
def index():
    posts = load_posts()
    return render_template("index.html", posts=posts)

@app.route("/post/<int:post_id>")
def post(post_id):
    posts = load_posts()
    p = next((x for x in posts if x["id"] == post_id), None)
    if not p:
        return "Post not found", 404
    return render_template("post.html", post=p)

@app.route("/new", methods=["GET", "POST"])
def new_post():
    if request.method == "POST":
        posts = load_posts()
        new_id = max((p["id"] for p in posts), default=0) + 1
        posts.append({
            "id": new_id,
            "title": request.form["title"],
            "content": request.form["content"],
            "author": request.form.get("author", "Anonymous"),
            "date": datetime.date.today().isoformat()
        })
        save_posts(posts)
        return redirect(url_for("index"))
    return render_template("new_post.html")

@app.route("/health")
def health():
    return {"status": "ok", "app": "SmartBlog"}, 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
