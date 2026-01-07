<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>AWS Rekognition</title>

<style>
body {
  background: linear-gradient(135deg, #667eea, #764ba2);
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
  padding: 40px;
  min-height: 100vh;
  margin: 0;
}
.container {
  max-width: 900px;
  margin: auto;
  background: white;
  padding: 40px;
  border-radius: 18px;
  box-shadow: 0 20px 40px rgba(0,0,0,0.1);
}
h2 {
  color: #333;
  margin-bottom: 30px;
  text-align: center;
  font-size: 28px;
}
.select-container {
  margin-bottom: 30px;
  text-align: center;
}
#feature {
  padding: 12px 24px;
  font-size: 16px;
  border: 2px solid #667eea;
  border-radius: 8px;
  background: white;
  color: #333;
  font-weight: 500;
  min-width: 300px;
  cursor: pointer;
}
.uploads {
  display: flex;
  gap: 30px;
  justify-content: center;
  flex-wrap: wrap;
  margin-bottom: 30px;
}
.box {
  border: 2px dashed #bbb;
  padding: 25px;
  width: 320px;
  text-align: center;
  border-radius: 12px;
  transition: all 0.3s ease;
  background: #f8f9ff;
}
.box:hover {
  border-color: #667eea;
  background: #f0f3ff;
}
.box.active {
  border-color: #667eea;
  border-style: solid;
}
img { 
  max-width: 100%; 
  max-height: 250px;
  display: none; 
  border-radius: 8px; 
  margin-top: 15px;
  box-shadow: 0 4px 12px rgba(0,0,0,0.1);
}
button {
  padding: 15px 40px;
  background: linear-gradient(135deg, #667eea, #764ba2);
  color: white;
  border: none;
  border-radius: 10px;
  cursor: pointer;
  font-size: 16px;
  font-weight: 600;
  display: block;
  margin: 0 auto 30px;
  transition: all 0.3s ease;
  box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
}
button:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}
button:disabled {
  opacity: 0.6;
  cursor: not-allowed;
  transform: none;
}
#result {
  margin-top: 30px;
  background: #f5f6ff;
  padding: 25px;
  border-radius: 12px;
  font-size: 16px;
  line-height: 1.6;
  min-height: 100px;
  border-left: 4px solid #667eea;
}
h3 { 
  margin-top: 0; 
  color: #444;
  border-bottom: 2px solid #e0e4ff;
  padding-bottom: 10px;
}
.success { 
  color: #10b981; 
  font-weight: bold;
  background: #d1fae5;
  padding: 12px;
  border-radius: 8px;
  display: inline-block;
}
.error { 
  color: #ef4444; 
  font-weight: bold;
  background: #fee2e2;
  padding: 12px;
  border-radius: 8px;
  display: inline-block;
}
.warning { 
  color: #f59e0b; 
  font-weight: bold;
}
.info { 
  color: #3b82f6; 
  font-weight: bold;
}
.loading {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 15px;
}
.spinner {
  width: 20px;
  height: 20px;
  border: 3px solid #e0e4ff;
  border-top: 3px solid #667eea;
  border-radius: 50%;
  animation: spin 1s linear infinite;
}
@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}
.result-item {
  background: white;
  padding: 12px 15px;
  margin: 8px 0;
  border-radius: 8px;
  border-left: 3px solid #667eea;
}
.result-item strong {
  color: #555;
}
</style>
</head>

<body>
<div class="container">
<h2>🧠 AWS Rekognition – Image Analyzer</h2>

<div class="select-container">
<select id="feature">
  <option value="labels">Label Detection</option>
  <option value="face_analysis">Face Analysis</option>
  <option value="face_compare">Face Comparison</option>
  <option value="celebrity">Celebrity Recognition</option>
  <option value="text">Text Detection</option>
  <option value="ppe">PPE Detection</option>
</select>
</div>

<div class="uploads">
  <div class="box" id="box1">
    <h4>📷 Image 1</h4>
    <input type="file" id="img1" accept="image/*"><br>
    <img id="p1">
    <div id="preview1" style="margin-top: 10px; color: #666; font-size: 14px;">No image selected</div>
  </div>

  <div class="box" id="box2" style="display:none">
    <h4>📷 Image 2</h4>
    <input type="file" id="img2" accept="image/*"><br>
    <img id="p2">
    <div id="preview2" style="margin-top: 10px; color: #666; font-size: 14px;">No image selected</div>
  </div>
</div>

<button onclick="analyze()" id="analyzeBtn">Analyze</button>

<div id="result">
  <div class="info">Upload image(s), select a feature, and click Analyze</div>
</div>
</div>

<script>
const LAMBDA_URL = "${lambda_url}";

let b1=null, b2=null;

feature.onchange = () => {
  box2.style.display = feature.value==="face_compare" ? "block" : "none";
  
  // Update box styling
  box1.classList.toggle('active', feature.value==="face_compare");
  box2.classList.toggle('active', feature.value==="face_compare");
  
  // Clear result on feature change
  result.innerHTML = '<div class="info">Upload image(s), select a feature, and click Analyze</div>';
};

img1.onchange = e => load(e,1);
img2.onchange = e => load(e,2);

function load(e,n){
  const file = e.target.files[0];
  if (!file) return;
  
  const r=new FileReader();
  r.onload=x=>{
    if(n===1){
      b1=x.target.result.split(',')[1];
      p1.src=x.target.result;
      p1.style.display="block";
      document.getElementById('preview1').innerHTML = '<span class="success">✓ ' + file.name + ' (' + formatBytes(file.size) + ')</span>';
    } else {
      b2=x.target.result.split(',')[1];
      p2.src=x.target.result;
      p2.style.display="block";
      document.getElementById('preview2').innerHTML = '<span class="success">✓ ' + file.name + ' (' + formatBytes(file.size) + ')</span>';
    }
    updateAnalyzeButton();
  };
  r.readAsDataURL(file);
}

function formatBytes(bytes) {
  if (bytes === 0) return '0 Bytes';
  const k = 1024;
  const sizes = ['Bytes', 'KB', 'MB'];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
}

function updateAnalyzeButton() {
  const btn = document.getElementById('analyzeBtn');
  const valid = b1 && (feature.value !== "face_compare" || b2);
  btn.disabled = !valid;
  btn.innerHTML = valid ? '🔍 Analyze Image' : '📤 Upload Required';
}

async function analyze(){
  const btn = document.getElementById('analyzeBtn');
  btn.disabled = true;
  btn.innerHTML = '<div class="loading"><div class="spinner"></div>Analyzing...</div>';
  
  result.innerHTML = '<div class="loading"><div class="spinner"></div>Processing image with AWS Rekognition...</div>';
  
  if(!b1) {
    result.innerHTML='<span class="error">❌ Please upload image 1</span>';
    btn.disabled = false;
    btn.innerHTML = '🔍 Analyze';
    return;
  }
  
  if(feature.value==="face_compare" && !b2) {
    result.innerHTML='<span class="error">❌ Please upload image 2 for face comparison</span>';
    btn.disabled = false;
    btn.innerHTML = '🔍 Analyze';
    return;
  }

  try {
    const body={feature:feature.value,image:b1};
    if(feature.value==="face_compare") body.image2=b2;

    const r=await fetch(LAMBDA_URL,{
      method:"POST",
      headers:{"Content-Type":"application/json"},
      body:JSON.stringify(body)
    });

    if (!r.ok) {
      throw new Error('HTTP ' + r.status + ': ' + r.statusText);
    }

    const d=await r.json();
    render(feature.value, d);
  } catch (error) {
    console.error('Error:', error);
    result.innerHTML='<span class="error">❌ Analysis failed: ' + error.message + '</span>';
  } finally {
    btn.disabled = false;
    btn.innerHTML = '🔍 Analyze Again';
  }
}

function render(type, d) {
  if(type==="labels"){
    const items = d.Labels.map(l => 
      '<div class="result-item">' +
        '<strong>' + l.Name + '</strong> - ' + l.Confidence.toFixed(1) + '% confidence' +
      '</div>'
    ).join("");
    
    result.innerHTML = 
      '<h3>🏷️ Detected Labels</h3>' +
      '<p><em>Found ' + d.Labels.length + ' labels:</em></p>' +
      items;
  }

  else if(type==="face_analysis"){
    if (!d.FaceDetails || d.FaceDetails.length === 0) {
      result.innerHTML = '<span class="warning">⚠️ No faces detected in the image</span>';
      return;
    }
    
    const f = d.FaceDetails[0];
    const emotion = f.Emotions.sort((a,b)=>b.Confidence-a.Confidence)[0];
    
    result.innerHTML = 
      '<h3>👤 Face Detected</h3>' +
      '<div class="result-item"><strong>Age:</strong> ' + f.AgeRange.Low + ' – ' + f.AgeRange.High + ' years</div>' +
      '<div class="result-item"><strong>Gender:</strong> ' + f.Gender.Value + ' (' + f.Gender.Confidence.toFixed(1) + '%)</div>' +
      '<div class="result-item"><strong>Smile:</strong> ' + (f.Smile.Value ? "Yes 😊" : "No") + ' (' + f.Smile.Confidence.toFixed(1) + '%)</div>' +
      '<div class="result-item"><strong>Beard:</strong> ' + (f.Beard.Value ? "Yes" : "No") + ' (' + f.Beard.Confidence.toFixed(1) + '%)</div>' +
      '<div class="result-item"><strong>Eyes Open:</strong> ' + (f.EyesOpen.Value ? "Yes" : "No") + ' (' + f.EyesOpen.Confidence.toFixed(1) + '%)</div>' +
      '<div class="result-item"><strong>Top Emotion:</strong> ' + emotion.Type + ' (' + emotion.Confidence.toFixed(1) + '%)</div>' +
      '<div class="result-item"><strong>Overall Confidence:</strong> ' + f.Confidence.toFixed(2) + '%</div>';
  }

  else if(type==="face_compare"){
    result.innerHTML = d.FaceMatches && d.FaceMatches.length
      ? '<span class="success">✅ Faces Match<br>Similarity: ' + d.FaceMatches[0].Similarity.toFixed(2) + '%</span>'
      : '<span class="error">❌ Faces Do Not Match</span>';
  }

  else if(type==="celebrity"){
    if (d.CelebrityFaces && d.CelebrityFaces.length) {
      const items = d.CelebrityFaces.map(c => 
        '<div class="result-item">' +
          '<strong>' + c.Name + '</strong> - ' + c.MatchConfidence.toFixed(1) + '% match confidence' +
        '</div>'
      ).join("");
      
      result.innerHTML = 
        '<h3>⭐ Celebrity Detected</h3>' +
        '<p><em>Found ' + d.CelebrityFaces.length + ' celebrity(s):</em></p>' +
        items;
    } else {
      result.innerHTML = '<span class="warning">⭐ No celebrities detected</span>';
    }
  }

  else if(type==="text"){
    // FIXED: Added text detection rendering
    if (d.TextDetections && d.TextDetections.length) {
      const items = d.TextDetections.map(t => 
        '<div class="result-item">' +
          '<strong>' + t.DetectedText + '</strong><br>' +
          'Type: ' + t.Type + ' | Confidence: ' + t.Confidence.toFixed(1) + '%' +
        '</div>'
      ).join("");
      
      result.innerHTML = 
        '<h3>📝 Text Detected</h3>' +
        '<p><em>Found ' + d.TextDetections.length + ' text item(s):</em></p>' +
        items;
    } else {
      result.innerHTML = '<span class="warning">📝 No text detected in the image</span>';
    }
  }

  else if(type==="ppe"){
    let html = '<h3>🦺 PPE Detection</h3>';
    if (!d.Persons || d.Persons.length === 0) {
      html += '<span class="warning">⚠️ No persons detected in the image</span>';
      result.innerHTML = html;
      return;
    }
    
    html += '<div class="result-item"><strong>Total Persons Detected:</strong> ' + d.Persons.length + '</div>';
    if (d.Summary) {
      html += '<div class="result-item"><strong>Persons With Required PPE:</strong> ' + (d.Summary.PersonsWithRequiredEquipment || 0) + '</div><br>';
    }

    d.Persons.forEach((p, idx) => {
      html += 
        '<hr style="border: 1px solid #e0e4ff;">' +
        '<h4>👤 Person ' + (idx + 1) + ' (ID: ' + p.Id + ')</h4>' +
        '<div class="result-item"><strong>Detection Confidence:</strong> ' + p.Confidence.toFixed(1) + '%</div>';

      if (p.BodyParts && p.BodyParts.length > 0) {
        p.BodyParts.forEach(bp => {
          html += '<div class="result-item">' +
                  '<strong>' + bp.Name.replace("_", " ").toUpperCase() + '</strong><br>';

          if (!bp.EquipmentDetections || bp.EquipmentDetections.length === 0) {
            html += 'No PPE detected<br>';
          } else {
            bp.EquipmentDetections.forEach(eq => {
              html += 
                'PPE Type: ' + eq.Type + '<br>' +
                'Covers Body Part: ' + (eq.CoversBodyPart ? "Yes ✅" : "No ❌") + '<br>' +
                'Confidence: ' + eq.Confidence.toFixed(1) + '%<br>';
            });
          }
          html += '</div>';
        });
      } else {
        html += '<div class="warning">No body parts analyzed</div>';
      }
    });

    result.innerHTML = html;
  }
}

// Initialize button state
updateAnalyzeButton();
</script>
</body>
</html>
