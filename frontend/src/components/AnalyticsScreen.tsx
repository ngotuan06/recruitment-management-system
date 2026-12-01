import React from 'react';

export default function AnalyticsScreen() {
    return (
        <div>
            <div className="mb-4">
                <h2 className="fw-bold text-dark mb-1">Màn hình 3.3: Analytics Báo cáo & Chấm điểm CV</h2>
                <p className="text-muted mb-0">Phụ trách: Nguyễn Đình Phúc (m1_phuc) & Nhật Minh (m4_minh)</p>
            </div>

            <div className="row g-4">
                <div className="col-md-6">
                    <div className="card border-0 shadow-sm rounded-3 p-4 bg-white">
                        <h5 className="fw-bold text-dark"><i className="bi bi-pie-chart-fill text-primary me-2"></i>Báo cáo Tuyển dụng</h5>
                        <small className="text-muted">Gọi SP sp_GetCompanyRecruitmentAnalytics</small>
                    </div>
                </div>
                <div className="col-md-6">
                    <div className="card border-0 shadow-sm rounded-3 p-4 bg-white">
                        <h5 className="fw-bold text-dark"><i className="bi bi-cpu-fill text-success me-2"></i>Chấm điểm CV & Kinh nghiệm</h5>
                        <small className="text-muted">Gọi 2 Hàm Cursor fn_CalculateCandidateJobMatchScore & fn_CalculateResumeExperienceMonths</small>
                    </div>
                </div>
            </div>
        </div>
    );
}