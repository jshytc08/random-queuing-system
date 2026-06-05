const API_URL = '/api/queue';

function toggleRefField() {
    const isBooked = document.getElementById('is-booked').value === 'true';
    const refGroup = document.getElementById('ref-group');
    if (isBooked) {
        refGroup.style.display = 'block';
    } else {
        refGroup.style.display = 'none';
        document.getElementById('slip-ref').value = '';
    }
}

async function updateSystemState() {
    try {
        const res = await fetch(`${API_URL}/status`);
        const state = await res.json();
        
        document.getElementById('appt-count').innerText = state.counts.APPT;
        document.getElementById('reg-count').innerText = state.counts.REG;
        
        const board = document.getElementById('live-board');
        const activeEntries = Object.entries(state.serving);
        
        if (activeEntries.length === 0) {
            board.innerHTML = "<p style='color:#7f8c8d; text-align:center;'>All windows are open and available.</p>";
        } else {
            board.innerHTML = activeEntries.map(([windowId, data]) => `
                <div class="monitor-row">
                    <span class="m-counter">${windowId}</span> 
                    <span class="m-arrow">➔</span> 
                    <span class="m-ticket">${data.ticket_id}</span>
                    <span style="font-size:1.1rem; color:#a9b1d6; margin-left:15px;">(${data.client_name} - ${data.service_type})</span>
                </div>
            `).join('');
        }
    } catch (err) {
        console.error("System Sync Error:", err);
    }
}

async function submitSlipCheckin() {
    const isBooked = document.getElementById('is-booked').value === 'true';
    const refNum = document.getElementById('slip-ref').value;
    const name = document.getElementById('slip-name').value;
    const service = document.getElementById('slip-service').value;
    
    const res = await fetch(`${API_URL}/checkin?ref_num=${encodeURIComponent(refNum)}&name=${encodeURIComponent(name)}&service=${encodeURIComponent(service)}&is_booked=${isBooked}`, { method: 'POST' });
    const ticket = await res.json();
    
    const box = document.getElementById('ticket-printout');
    box.innerHTML = `ASSIGNED TICKET:<br><span style="font-size:2.2rem; color:#2ecc71;">${ticket.ticket_id}</span><br><small>Ref: ${ticket.reference_number}</small>`;
    box.classList.remove('hidden');
    
    updateSystemState();
    setTimeout(() => box.classList.add('hidden'), 5000);
}

async function serveNextSlip() {
    const windowId = document.getElementById('counter-select').value;
    const res = await fetch(`${API_URL}/next`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ counter_id: windowId })
    });
    const data = await res.json();
    
    const statusBox = document.getElementById('counter-status');
    if (!data.ticket) {
        statusBox.innerText = "No clients waiting in queue.";
    } else {
        statusBox.innerHTML = `Serving: <strong style="color:#73daca;">${data.ticket.ticket_id}</strong><br><small>${data.ticket.client_name} [${data.ticket.service_type}]</small>`;
    }
    updateSystemState();
}

async function completeSlip() {
    const windowId = document.getElementById('counter-select').value;
    await fetch(`${API_URL}/complete`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ counter_id: windowId })
    });
    
    document.getElementById('counter-status').innerText = "Window Status: Idle";
    updateSystemState();
}

// Initialize and setup backgrounds loops
setInterval(updateSystemState, 2000);
window.onload = () => {
    toggleRefField();
    updateSystemState();
};