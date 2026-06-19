// Grab DOM elements we need to interact with
const cityInput = document.getElementById('city-input');
const searchBtn = document.getElementById('search-btn');
const weatherCard = document.getElementById('weather-card');
const errorCard = document.getElementById('error-card');

const weatherCity = document.getElementById('weather-city');
const weatherTemp = document.getElementById('weather-temp');
const weatherDesc = document.getElementById('weather-desc');
const weatherHumidity = document.getElementById('weather-humidity');
const weatherSource = document.getElementById('weather-source');
const errorMsg = document.getElementById('error-msg');

// Define our local Backend API URL (port 5000)
const API_URL = "http://localhost:5000/api/weather";

async function fetchWeather() {
  const city = cityInput.value.trim();
  
  if (!city) {
    showError("Please enter a city name.");
    return;
  }

  try {
    // Hide previous states
    errorCard.style.display = 'none';
    
    // Fetch data asynchronously from our Flask API
    const response = await fetch(`${API_URL}?city=${encodeURIComponent(city)}`);
    const data = await response.json();

    if (response.ok) {
      // Success: Populate the weather card with our JSON data
      weatherCity.textContent = data.city;
      weatherTemp.textContent = data.temp.toFixed(1);
      weatherDesc.textContent = data.description;
      weatherHumidity.textContent = `${data.humidity}%`;
      
      // Highlight the data source
      weatherSource.textContent = data.source;
      if (data.source === 'cache') {
        weatherSource.style.backgroundColor = '#10b981'; // Green for database cache hit
      } else {
        weatherSource.style.backgroundColor = '#0369a1'; // Blue for API mock/external fetch
      }

      // Show the card
      weatherCard.style.display = 'block';
    } else {
      // Backend returned an error response (e.g. 400 or 500)
      showError(data.error || "Failed to fetch weather data.");
    }
  } catch (error) {
    // Connection error (e.g., backend Flask server is offline)
    showError("Cannot connect to backend server. Make sure Flask app.py is running on port 5000.");
  }
}

function showError(message) {
  weatherCard.style.display = 'none';
  errorMsg.textContent = message;
  errorCard.style.display = 'block';
}

// Bind search function to click event
searchBtn.addEventListener('click', fetchWeather);

// Allow searching by pressing "Enter" key
cityInput.addEventListener('keypress', (e) => {
  if (e.key === 'Enter') {
    fetchWeather();
  }
});