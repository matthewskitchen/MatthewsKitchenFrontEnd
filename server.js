const express = require("express");
const path = require("path");

const app = express();

// Serve Flutter web build
app.use(express.static(path.join(__dirname, "build/web")));

app.get("*", (req, res) => {
  res.sendFile(path.join(__dirname, "build/web/index.html"));
});

const port = process.env.PORT || 8080;
app.listen(port, () => {
  console.log("Flutter Web running on port", port);
});
