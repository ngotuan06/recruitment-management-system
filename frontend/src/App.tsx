import React, { useState } from 'react';
import JobPostingManager from './components/JobPostingManager';
import JobSearchScreen from './components/JobSearchScreen';
import AnalyticsScreen from './components/AnalyticsScreen';

export default function App() {
  const [activeTab, setActiveTab] = useState<'M31' | 'M32' | 'M33'>('M31');

  return (
    <div className="d-flex min-vh-100 bg-light">
      {/* SIDEBAR NAVIGATION */}
      <aside className="bg-dark text-white p-3 d-flex flex-column" style={{ width: '270px' }}>
        <div className="d-flex align-items-center mb-4 px-2">
          <i className="bi bi-rocket-takeoff-fill text-primary fs-3 me-2"></i>
          <div>
            <span className="fs-5 fw-bold d-block">RecruitHub</span>
            <small className="text-white-50 fs-8">Assignment 2 — Nhóm 2</small>
          </div>
        </div>

        <ul className="nav nav-pills flex-column mb-auto">
          <li className="nav-item mb-2">
            <button
              className={`nav-link w-100 text-start d-flex align-items-center ${activeTab === 'M31' ? 'active bg-primary fw-bold' : 'text-white-50'}`}
              onClick={() => setActiveTab('M31')}
            >
              <i className="bi bi-pencil-square me-2 fs-5"></i>
              <div>
                <div>Màn hình 3.1</div>
                <small className="d-block opacity-75" style={{ fontSize: '0.75rem' }}>Quản lý Bài đăng (Tuấn)</small>
              </div>
            </button>
          </li>

          <li className="nav-item mb-2">
            <button
              className={`nav-link w-100 text-start d-flex align-items-center ${activeTab === 'M32' ? 'active bg-primary fw-bold' : 'text-white-50'}`}
              onClick={() => setActiveTab('M32')}
            >
              <i className="bi bi-search me-2 fs-5"></i>
              <div>
                <div>Màn hình 3.2</div>
                <small className="d-block opacity-75" style={{ fontSize: '0.75rem' }}>Tìm kiếm & Lọc (Minh)</small>
              </div>
            </button>
          </li>

          <li className="nav-item mb-2">
            <button
              className={`nav-link w-100 text-start d-flex align-items-center ${activeTab === 'M33' ? 'active bg-primary fw-bold' : 'text-white-50'}`}
              onClick={() => setActiveTab('M33')}
            >
              <i className="bi bi-bar-chart-line-fill me-2 fs-5"></i>
              <div>
                <div>Màn hình 3.3</div>
                <small className="d-block opacity-75" style={{ fontSize: '0.75rem' }}>Analytics (Phúc & Minh)</small>
              </div>
            </button>
          </li>
        </ul>

        <hr className="border-secondary" />
        <div className="px-2 d-flex align-items-center">
          <div className="bg-primary rounded-circle text-white d-flex align-items-center justify-content-center me-2" style={{ width: '38px', height: '38px' }}>
            <strong>N2</strong>
          </div>
          <div>
            <div className="fw-bold fs-7">HR Admin</div>
            <small className="text-muted fs-8">recruitment_db</small>
          </div>
        </div>
      </aside>

      {/* MAIN CONTENT AREA */}
      <main className="flex-grow-1 p-4 overflow-auto">
        {activeTab === 'M31' && <JobPostingManager />}
        {activeTab === 'M32' && <JobSearchScreen />}
        {activeTab === 'M33' && <AnalyticsScreen />}
      </main>
    </div>
  );
}