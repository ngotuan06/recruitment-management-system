import React, { useState } from 'react';

export default function JobSearchScreen() {
    const [filter, setFilter] = useState({ keyword: '', jobLevel: '', status: 'ALL' });

    return (
        <div>
            <div className="mb-4">
                <h2 className="fw-bold text-dark mb-1">Màn hình 3.2: Tìm kiếm & Lọc bài đăng</h2>
                <p className="text-muted mb-0">Phụ trách: Phạm Nguyễn Nhật Minh (m4_minh) — Gọi Stored Procedure sp_SearchJobPostings</p>
            </div>

            <div className="card border-0 shadow-sm rounded-3 p-4 mb-4 bg-white">
                <div className="row g-3">
                    <div className="col-md-6">
                        <label className="form-label fw-bold fs-7 text-muted">Từ khóa tìm kiếm (Title, Company, Description)</label>
                        <input
                            type="text"
                            className="form-control bg-light"
                            placeholder="Nhập từ khóa cần tìm..."
                            value={filter.keyword}
                            onChange={(e) => setFilter({ ...filter, keyword: e.target.value })}
                        />
                    </div>
                    <div className="col-md-3">
                        <label className="form-label fw-bold fs-7 text-muted">Cấp bậc</label>
                        <select className="form-select bg-light" value={filter.jobLevel} onChange={(e) => setFilter({ ...filter, jobLevel: e.target.value })}>
                            <option value="">-- Tất cả --</option>
                            <option value="Junior">Junior</option>
                            <option value="Senior">Senior</option>
                        </select>
                    </div>
                    <div className="col-md-3 d-flex align-items-end">
                        <button className="btn btn-primary w-100 fw-bold"><i className="bi bi-search me-1"></i>Tìm kiếm</button>
                    </div>
                </div>
            </div>

            <div className="card border-0 shadow-sm rounded-3 p-4 text-center text-muted">
                <i className="bi bi-code-slash fs-1 text-primary"></i>
                <p className="mb-0 mt-2">Khu vực hiển thị danh sách kết quả tìm kiếm của Nhật Minh (m4_minh)</p>
            </div>
        </div>
    );
}