// ai-load.js: steady traffic for the model server. k6 run -e RATE=1 -e DURATION=3m ai-load.js
import http from 'k6/http';
export const options = {
  scenarios: { ai: { executor: 'constant-arrival-rate', rate: Number(__ENV.RATE || 1), timeUnit: '1s',
                     duration: __ENV.DURATION || '3m', preAllocatedVUs: 20, maxVUs: 60 } },
};
const tickets = ['My laptop screen keeps flickering and I cannot work', 'VPN drops every ten minutes when I work from home',
  'Please install the new version of the reporting app on my machine when you have time',
  'The whole team cannot log in to payroll, it is urgent', 'Printer on floor 3 is jammed again'];
const teams = ['shop', 'shop', 'search', 'payments'];
export default function () {
  const body = JSON.stringify({ model: 'lab-mimic', messages: [
    { role: 'system', content: 'Classify the ticket. category must be one of: access, network, hardware, software, account, other.' },
    { role: 'user', content: tickets[Math.floor(Math.random() * tickets.length)] }] });
  http.post('https://models.lab.example/v1/chat/completions', body,
    { headers: { 'Content-Type': 'application/json', 'X-Team': teams[Math.floor(Math.random() * teams.length)] }, timeout: '60s' });
}
