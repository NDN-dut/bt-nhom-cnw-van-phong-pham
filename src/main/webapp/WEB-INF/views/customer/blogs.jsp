<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ include file="../common/header.jsp" %>

<c:choose>
    <c:when test="${not empty post}">
        <article class="article-page">
            <header class="article-header">
                <nav class="article-breadcrumb" aria-label="Đường dẫn điều hướng">
                    <a href="${ctx}/home">Trang chủ</a><span aria-hidden="true">/</span>
                    <a href="${ctx}/blogs">Bài viết</a><span aria-hidden="true">/</span>
                    <span aria-current="page">Góc chia sẻ</span>
                </nav>
                <h1><c:out value="${post.title}"/></h1>
                <div class="article-meta">
                    <span class="article-avatar" aria-hidden="true">
                        <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6"><circle cx="12" cy="8" r="4"/><path d="M4 21v-2a8 8 0 0 1 16 0v2"/></svg>
                    </span>
                    <span><c:out value="${post.authorName}"/></span>
                    <span class="article-meta-divider" aria-hidden="true">·</span>
                    <time datetime="<fmt:formatDate value='${post.publishedAt}' pattern='yyyy-MM-dd'/>"><fmt:formatDate value="${post.publishedAt}" pattern="dd/MM/yyyy"/></time>
                </div>
            </header>
            <figure class="article-hero">
                <img class="article-cover" src="<c:out value='${ctx}/${post.coverImage}'/>" alt="<c:out value='${post.title}'/>" width="1664" height="941" fetchpriority="high">
            </figure>
            <div class="article-body">
                <p class="article-summary"><c:out value="${post.summary}"/></p>
                <div class="article-content">
                    <c:forEach var="block" items="${post.contentBlocks}">
                        <c:set var="paragraph" value="${fn:trim(block)}"/>
                        <c:if test="${not empty paragraph}">
                            <c:choose>
                                <c:when test="${fn:startsWith(paragraph, '## ')}"><h2><c:out value="${fn:substringAfter(paragraph, '## ')}"/></h2></c:when>
                                <c:otherwise><p><c:out value="${paragraph}"/></p></c:otherwise>
                            </c:choose>
                        </c:if>
                    </c:forEach>
                </div>
                <footer class="article-footer">
                    <p>Tìm những món đồ phù hợp cho góc học tập và công việc của bạn.</p>
                    <div class="article-footer-links">
                        <a href="${ctx}/blogs" class="btn btn-outline">← Tất cả bài viết</a>
                        <a href="${ctx}/products" class="btn btn-primary">Khám phá sản phẩm</a>
                    </div>
                </footer>
            </div>
        </article>
    </c:when>
    <c:otherwise>
        <div class="section-header"><h1 class="section-title">Góc cảm hứng</h1></div>
        <form action="${ctx}/blogs" method="get" class="admin-filter-bar mb-16">
            <label class="admin-filter-field admin-filter-search"><span>Tìm bài viết</span>
                <input type="search" name="q" class="form-control" maxlength="180" value="<c:out value='${keyword}'/>" placeholder="Tìm theo tiêu đề hoặc mô tả">
            </label>
            <button class="btn btn-primary" type="submit">Tìm kiếm</button>
            <a href="${ctx}/blogs" class="btn btn-outline">Đặt lại</a>
        </form>
        <p class="text-muted">${totalPosts} bài viết</p>
        <div class="blog-grid">
            <c:forEach var="row" items="${posts}">
                <article class="blog-card panel-card">
                    <a href="${ctx}/blogs/<c:out value='${row.slug}'/>" class="blog-cover">
                        <img src="<c:out value='${ctx}/${row.coverImage}'/>" alt="<c:out value='${row.title}'/>" loading="lazy">
                    </a>
                    <div class="blog-card-body">
                        <p class="text-muted"><fmt:formatDate value="${row.publishedAt}" pattern="dd/MM/yyyy"/></p>
                        <h2><a href="${ctx}/blogs/<c:out value='${row.slug}'/>"><c:out value="${row.title}"/></a></h2>
                        <p><c:out value="${row.summary}"/></p>
                        <a href="${ctx}/blogs/<c:out value='${row.slug}'/>">Đọc bài viết →</a>
                    </div>
                </article>
            </c:forEach>
        </div>
        <c:if test="${empty posts}"><p class="panel-card">Chưa có bài viết phù hợp. Bạn có thể thử từ khóa khác.</p></c:if>
        <c:set var="paginationPath" value="/blogs"/>
        <%@ include file="../common/content-pagination.jspf" %>
    </c:otherwise>
</c:choose>
<%@ include file="../common/footer.jsp" %>
