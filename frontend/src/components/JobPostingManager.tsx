import React, { useState } from 'react';
import axios from 'axios';

const API_BASE_URL = 'http://localhost:8000/api';

export interface JobPosting {
    JobID?: number | string;
    CompanyID: number;
    EmployerID: number;
    Title: string;
    JobLevel: 'Intern' | 'Fresher' | 'Junior' | 'Mid-Level' | 'Senior' | 'Leader' | 'Manager';
    SalaryMin: number;
    SalaryMax: number;
    Work_Address: string;
    IsNegotiable: number;
    EmploymentType: 'Full-time' | 'Part-time' | 'Contract' | 'Internship' | 'Freelance';
    WorkingHours: string;
    Posted_Date: string;
    Status: 'Active' | 'Draft' | 'Paused' | 'Closed' | 'Expired';
    Description: string;
    Requirement: string;
    CategoryID: number;
}

export default function JobPostingManager() {
    const [jobs, setJobs] = useState<JobPosting[]>([
        {
            JobID: 101,
            Title: 'Senior Java Backend Engineer',
            CompanyID: 1,
            EmployerID: 7,
            JobLevel: 'Senior',
            SalaryMin: 1500,
            SalaryMax: 2500,
            Work_Address: 'Quận 1, TP. Hồ Chí Minh',
            IsNegotiable: 0,
            EmploymentType: 'Full-time',
            WorkingHours: '8h/ngày (T2 - T6)',
            Posted_Date: '2026-03-25',
            Status: 'Active',
            Description: 'Phát triển Microservices với Spring Boot & MySQL',
            Requirement: 'Tối thiểu 3 năm kinh nghiệm',
            CategoryID: 1
        },
        {
            JobID: 102,
            Title: 'Frontend React Developer (TypeScript)',
            CompanyID: 1,
            EmployerID: 7,
            JobLevel: 'Mid-Level',
            SalaryMin: 1000,
            SalaryMax: 1800,
            Work_Address: 'Quận 3, TP. Hồ Chí Minh',
            IsNegotiable: 0,
            EmploymentType: 'Full-time',
            WorkingHours: '8h/ngày (T2 - T6)',
            Posted_Date: '2026-03-26',
            Status: 'Active',
            Description: 'Xây dựng giao diện tuyển dụng React + TypeScript',
            Requirement: 'Thành thạo React, Axios, Bootstrap',
            CategoryID: 1
        }
    ]);

    const [activeTab, setActiveTab] = useState<'ALL' | 'Active' | 'Draft' | 'Closed'>('ALL');
    const [searchTerm, setSearchTerm] = useState('');
    const [isModalOpen, setIsModalOpen] = useState(false);
    const [modalMode, setModalMode] = useState<'CREATE' | 'EDIT'>('CREATE');
    const [alert, setAlert] = useState({ show: false, type: '', message: '' });

    const initialFormState: JobPosting = {
        JobID: '',
        CompanyID: 1,
        EmployerID: 7,
        Title: '',
        JobLevel: 'Mid-Level',
        SalaryMin: 1000,
        SalaryMax: 2000,
        Work_Address: 'Quận 1, TP. Hồ Chí Minh',
        IsNegotiable: 0,
        EmploymentType: 'Full-time',
        WorkingHours: '8h/ngày (T2 - T6)',
        Posted_Date: new Date().toISOString().slice(0, 10),
        Status: 'Active',
        Description: '',
        Requirement: '',
        CategoryID: 1
    };

    const [formData, setFormData] = useState<JobPosting>(initialFormState);

    const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>) => {
        const { name, value, type } = e.target;
        const isCheckbox = type === 'checkbox';
        const checked = (e.target as HTMLInputElement).checked;
        setFormData(prev => ({ ...prev, [name]: isCheckbox ? (checked ? 1 : 0) : value }));
    };

    const openCreateModal = () => {
        setModalMode('CREATE');
        setFormData(initialFormState);
        setIsModalOpen(true);
    };

    const openEditModal = (job: JobPosting) => {
        setModalMode('EDIT');
        setFormData({ ...job });
        setIsModalOpen(true);
    };

    const handleSave = async () => {
        if (!formData.Title.trim()) {
            setAlert({ show: true, type: 'danger', message: '[VALIDATION] Vui lòng nhập tiêu đề bài đăng!' });
            return;
        }

        try {
            if (modalMode === 'CREATE') {
                const res = await axios.post(`${API_BASE_URL}/job-postings`, formData);
                const newJobId = res.data?.job_id || Math.floor(Math.random() * 900) + 200;
                setJobs([{ ...formData, JobID: newJobId }, ...jobs]);
                setAlert({ show: true, type: 'success', message: `Thêm bài đăng thành công! (#${newJobId})` });
            } else {
                await axios.put(`${API_BASE_URL}/job-postings/${formData.JobID}`, formData);
                setJobs(jobs.map(j => j.JobID === formData.JobID ? { ...formData } : j));
                setAlert({ show: true, type: 'success', message: `Cập nhật thành công bài đăng #${formData.JobID}` });
            }
            setIsModalOpen(false);
        } catch (err: any) {
            setAlert({ show: true, type: 'danger', message: err.response?.data?.detail || 'Lỗi khi lưu bài đăng tuyển dụng!' });
        }
    };

    const handleDelete = async (jobId?: number | string) => {
        if (!jobId) return;
        if (!window.confirm(`Xác nhận xóa bài đăng tuyển dụng #${jobId}?`)) return;

        try {
            await axios.delete(`${API_BASE_URL}/job-postings/${jobId}?employer_id=${formData.EmployerID}`);
            setJobs(jobs.filter(j => j.JobID !== jobId));
            setAlert({ show: true, type: 'success', message: `Đã xóa thành công bài đăng #${jobId}` });
        } catch (err: any) {
            setAlert({ show: true, type: 'danger', message: err.response?.data?.detail || 'Lỗi khi xóa bài đăng tuyển dụng!' });
        }
    };

    const filteredJobs = jobs.filter(job => {
        const matchStatus = activeTab === 'ALL' || job.Status === activeTab;
        const matchSearch = job.Title.toLowerCase().includes(searchTerm.toLowerCase()) ||
            job.Work_Address.toLowerCase().includes(searchTerm.toLowerCase());
        return matchStatus && matchSearch;
    });

    return (
        <div className="pb-5">
            {/* HEADER SECTION */}
            <div className="d-flex justify-content-between align-items-center mb-4">
                <div>
                    <h3 className="fw-bold text-dark mb-1">Quản lý Bài đăng Tuyển dụng</h3>
                    <p className="text-muted mb-0 fs-7">Hệ thống quản trị HR & đồng bộ thuộc tính dẫn xuất realtime</p>
                </div>
                <button className="btn btn-primary shadow-sm fw-bold px-4 py-2 rounded-3 d-flex align-items-center" onClick={openCreateModal}>
                    <i className="bi bi-plus-lg me-2"></i>Tạo tin tuyển dụng
                </button>
            </div>

            {/* ALERT NOTIFICATION */}
            {alert.show && (
                <div className={`alert alert-${alert.type} alert-dismissible fade show border-0 shadow-sm mb-4`} role="alert">
                    <i className={`bi ${alert.type === 'success' ? 'bi-check-circle-fill' : 'bi-exclamation-triangle-fill'} me-2 fs-5 align-middle`}></i>
                    <span className="align-middle">{alert.message}</span>
                    <button type="button" className="btn-close" onClick={() => setAlert({ ...alert, show: false })}></button>
                </div>
            )}

            {/* STATS OVERVIEW CARDS - ĐÃ KHÓA CHIỀU CAO ĐỒNG ĐỀU */}
            <div className="row g-3 mb-4">
                <div className="col-md-4">
                    <div className="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                        <div className="d-flex align-items-center justify-content-between h-100">
                            <div>
                                <span className="text-muted fs-7 text-uppercase fw-bold text-nowrap">Tổng bài đăng</span>
                                <h2 className="fw-bold mb-0 text-dark mt-1">{jobs.length}</h2>
                            </div>
                            <div className="bg-primary bg-opacity-10 p-3 rounded-4 text-primary d-flex align-items-center justify-content-center" style={{ width: '56px', height: '56px' }}>
                                <i className="bi bi-journal-text fs-4"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <div className="col-md-4">
                    <div className="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                        <div className="d-flex align-items-center justify-content-between h-100">
                            <div>
                                <span className="text-muted fs-7 text-uppercase fw-bold text-nowrap">Đang tuyển</span>
                                <h2 className="fw-bold mb-0 text-success mt-1">{jobs.filter(j => j.Status === 'Active').length}</h2>
                            </div>
                            <div className="bg-success bg-opacity-10 p-3 rounded-4 text-success d-flex align-items-center justify-content-center" style={{ width: '56px', height: '56px' }}>
                                <i className="bi bi-broadcast fs-4"></i>
                            </div>
                        </div>
                    </div>
                </div>

                <div className="col-md-4">
                    <div className="card border-0 shadow-sm rounded-4 p-3 bg-white h-100">
                        <div className="d-flex align-items-center justify-content-between h-100">
                            <div>
                                <span className="text-muted fs-7 text-uppercase fw-bold text-nowrap">Bản nháp / Đóng</span>
                                <h2 className="fw-bold mb-0 text-warning mt-1">{jobs.filter(j => j.Status !== 'Active').length}</h2>
                            </div>
                            <div className="bg-warning bg-opacity-10 p-3 rounded-4 text-warning d-flex align-items-center justify-content-center" style={{ width: '56px', height: '56px' }}>
                                <i className="bi bi-file-earmark-lock fs-4"></i>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            {/* FILTER & DATA TABLE CARD - ĐÃ CÂN BẰNG ĐỘ RỘNG CÁC CỘT */}
            <div className="card border-0 shadow-sm rounded-4 overflow-hidden bg-white">
                <div className="card-header bg-white p-3 px-4 border-bottom d-flex flex-wrap align-items-center justify-content-between gap-3">
                    {/* TAB FILTERS */}
                    <ul className="nav nav-pills card-header-pills">
                        <li className="nav-item">
                            <button className={`nav-link rounded-3 px-3 py-1-5 fs-7 fw-semibold ${activeTab === 'ALL' ? 'active' : 'text-secondary'}`} onClick={() => setActiveTab('ALL')}>
                                Tất cả ({jobs.length})
                            </button>
                        </li>
                        <li className="nav-item">
                            <button className={`nav-link rounded-3 px-3 py-1-5 fs-7 fw-semibold ${activeTab === 'Active' ? 'active' : 'text-secondary'}`} onClick={() => setActiveTab('Active')}>
                                Active ({jobs.filter(j => j.Status === 'Active').length})
                            </button>
                        </li>
                        <li className="nav-item">
                            <button className={`nav-link rounded-3 px-3 py-1-5 fs-7 fw-semibold ${activeTab === 'Draft' ? 'active' : 'text-secondary'}`} onClick={() => setActiveTab('Draft')}>
                                Bản nháp ({jobs.filter(j => j.Status === 'Draft').length})
                            </button>
                        </li>
                    </ul>

                    {/* QUICK SEARCH */}
                    <div className="input-group" style={{ width: '280px' }}>
                        <span className="input-group-text bg-light border-end-0"><i className="bi bi-search text-muted"></i></span>
                        <input
                            type="text"
                            className="form-control bg-light border-start-0 fs-7"
                            placeholder="Tìm theo tiêu đề, địa điểm..."
                            value={searchTerm}
                            onChange={(e) => setSearchTerm(e.target.value)}
                        />
                    </div>
                </div>

                {/* TABLE BẢNG ĐIỀU CHỈNH CHUẨN THẲNG HÀNG */}
                <div className="table-responsive">
                    <table className="table table-hover align-middle mb-0">
                        <thead className="table-light text-secondary fs-8 text-uppercase">
                            <tr>
                                <th className="ps-4 text-nowrap" style={{ width: '80px' }}>Mã Tin</th>
                                <th style={{ minWidth: '220px' }}>Tiêu đề Vị trí</th>
                                <th className="text-nowrap" style={{ width: '110px' }}>Cấp bậc</th>
                                <th className="text-nowrap" style={{ width: '150px' }}>Mức lương ($)</th>
                                <th style={{ minWidth: '180px' }}>Địa điểm</th>
                                <th className="text-nowrap text-center" style={{ width: '130px' }}>Trạng thái</th>
                                <th className="text-end pe-4 text-nowrap" style={{ width: '150px' }}>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody className="fs-7">
                            {filteredJobs.length > 0 ? (
                                filteredJobs.map((job) => (
                                    <tr key={job.JobID}>
                                        <td className="ps-4 fw-bold text-secondary">#{job.JobID}</td>
                                        <td>
                                            <div className="fw-bold text-dark">{job.Title}</div>
                                            <small className="text-muted"><i className="bi bi-clock me-1"></i>{job.EmploymentType}</small>
                                        </td>
                                        <td><span className="badge bg-light text-dark border px-2 py-1 fw-normal">{job.JobLevel}</span></td>
                                        <td className="fw-bold text-primary">${job.SalaryMin.toLocaleString()} - ${job.SalaryMax.toLocaleString()}</td>
                                        <td className="text-muted"><i className="bi bi-geo-alt me-1"></i>{job.Work_Address}</td>
                                        <td className="text-center">
                                            <span className={`badge rounded-pill px-3 py-2 fw-semibold ${job.Status === 'Active' ? 'bg-success bg-opacity-10 text-success' : 'bg-warning bg-opacity-10 text-warning'
                                                }`}>
                                                ● {job.Status}
                                            </span>
                                        </td>
                                        <td className="text-end pe-4">
                                            <div className="d-inline-flex gap-1">
                                                <button className="btn btn-sm btn-outline-primary px-2 py-1 rounded-2" onClick={() => openEditModal(job)}>
                                                    <i className="bi bi-pencil-square me-1"></i>Sửa
                                                </button>
                                                <button className="btn btn-sm btn-outline-danger px-2 py-1 rounded-2" onClick={() => handleDelete(job.JobID)}>
                                                    <i className="bi bi-trash me-1"></i>Xóa
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                ))
                            ) : (
                                <tr>
                                    <td colSpan={7} className="text-center py-5 text-muted">
                                        <i className="bi bi-inbox fs-2 d-block text-secondary mb-2"></i>
                                        Không tìm thấy bài đăng tuyển dụng phù hợp.
                                    </td>
                                </tr>
                            )}
                        </tbody>
                    </table>
                </div>
            </div>

            {/* MODAL DIALOG */}
            {isModalOpen && (
                <div className="modal fade show d-block" style={{ backgroundColor: 'rgba(0,0,0,0.5)', backdropFilter: 'blur(3px)' }}>
                    <div className="modal-dialog modal-lg modal-dialog-centered">
                        <div className="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                            <div className="modal-header bg-primary text-white p-3 px-4">
                                <h5 className="modal-title fw-bold fs-6">
                                    <i className="bi bi-briefcase me-2"></i>
                                    {modalMode === 'CREATE' ? 'Tạo mới Tin tuyển dụng' : `Cập nhật Tin tuyển dụng #${formData.JobID}`}
                                </h5>
                                <button type="button" className="btn-close btn-close-white" onClick={() => setIsModalOpen(false)}></button>
                            </div>

                            <div className="modal-body p-4 bg-white fs-7">
                                <form onSubmit={(e) => e.preventDefault()}>
                                    <div className="text-primary fw-bold text-uppercase border-bottom pb-2 mb-3 fs-8">
                                        <i className="bi bi-info-circle me-2"></i>1. Thông tin chung & Trạng thái
                                    </div>
                                    <div className="row g-3 mb-4">
                                        <div className="col-md-4">
                                            <label className="form-label fw-bold">Company ID (*)</label>
                                            <input type="number" className="form-control fs-7" name="CompanyID" value={formData.CompanyID} onChange={handleChange} required />
                                        </div>
                                        <div className="col-md-4">
                                            <label className="form-label fw-bold">Employer ID (*)</label>
                                            <input type="number" className="form-control fs-7" name="EmployerID" value={formData.EmployerID} onChange={handleChange} required />
                                        </div>
                                        <div className="col-md-4">
                                            <label className="form-label fw-bold">Trạng thái (*)</label>
                                            <select className="form-select fs-7 fw-bold text-primary" name="Status" value={formData.Status} onChange={handleChange}>
                                                <option value="Active">Active (Đang tuyển)</option>
                                                <option value="Draft">Draft (Bản nháp)</option>
                                                <option value="Closed">Closed (Đã đóng)</option>
                                            </select>
                                        </div>
                                    </div>

                                    <div className="text-primary fw-bold text-uppercase border-bottom pb-2 mb-3 fs-8">
                                        <i className="bi bi-card-heading me-2"></i>2. Chi tiết vị trí & Mức lương
                                    </div>
                                    <div className="row g-3 mb-3">
                                        <div className="col-md-8">
                                            <label className="form-label fw-bold">Tiêu đề vị trí tuyển dụng (*)</label>
                                            <input type="text" className="form-control fs-7" name="Title" value={formData.Title} onChange={handleChange} required placeholder="Ví dụ: Senior Backend Engineer" />
                                        </div>
                                        <div className="col-md-4">
                                            <label className="form-label fw-bold">Cấp bậc</label>
                                            <select className="form-select fs-7" name="JobLevel" value={formData.JobLevel} onChange={handleChange}>
                                                <option value="Intern">Intern</option>
                                                <option value="Fresher">Fresher</option>
                                                <option value="Junior">Junior</option>
                                                <option value="Mid-Level">Mid-Level</option>
                                                <option value="Senior">Senior</option>
                                                <option value="Manager">Manager</option>
                                            </select>
                                        </div>

                                        <div className="col-md-4">
                                            <label className="form-label fw-bold">Lương tối thiểu ($)</label>
                                            <input type="number" className="form-control fs-7" name="SalaryMin" value={formData.SalaryMin} onChange={handleChange} />
                                        </div>
                                        <div className="col-md-4">
                                            <label className="form-label fw-bold">Lương tối đa ($)</label>
                                            <input type="number" className="form-control fs-7" name="SalaryMax" value={formData.SalaryMax} onChange={handleChange} />
                                        </div>
                                        <div className="col-md-4">
                                            <label className="form-label fw-bold">Loại hình</label>
                                            <select className="form-select fs-7" name="EmploymentType" value={formData.EmploymentType} onChange={handleChange}>
                                                <option value="Full-time">Full-time</option>
                                                <option value="Part-time">Part-time</option>
                                                <option value="Contract">Contract</option>
                                                <option value="Remote">Remote</option>
                                            </select>
                                        </div>

                                        <div className="col-12">
                                            <label className="form-label fw-bold">Địa điểm làm việc</label>
                                            <input type="text" className="form-control fs-7" name="Work_Address" value={formData.Work_Address} onChange={handleChange} />
                                        </div>

                                        <div className="col-12">
                                            <label className="form-label fw-bold">Mô tả công việc</label>
                                            <textarea className="form-control fs-7" rows={3} name="Description" value={formData.Description} onChange={handleChange} placeholder="Mô tả chi tiết nhiệm vụ..."></textarea>
                                        </div>
                                    </div>
                                </form>
                            </div>

                            <div className="modal-footer bg-light p-3 px-4">
                                <button type="button" className="btn btn-light border px-4 rounded-3 fw-bold fs-7" onClick={() => setIsModalOpen(false)}>Hủy bỏ</button>
                                <button type="button" className={`btn ${modalMode === 'CREATE' ? 'btn-success' : 'btn-primary'} px-4 rounded-3 fw-bold fs-7`} onClick={handleSave}>
                                    <i className={`bi ${modalMode === 'CREATE' ? 'bi-plus-circle' : 'bi-save'} me-1`}></i>
                                    {modalMode === 'CREATE' ? 'Xác nhận Thêm mới' : 'Lưu Thay đổi'}
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
}