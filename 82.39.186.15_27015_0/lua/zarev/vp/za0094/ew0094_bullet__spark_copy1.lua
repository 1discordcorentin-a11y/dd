-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__spark_copy1.lua
local H = ...
local band = H.band
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r1 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r6 = A.EmtMat0Attr[1]
			K[15] = A.EmtMat0Attr[2]
			K[10] = A.EmtMat0Attr[3]
			r7 = A.EmtMat0Attr[4]
			r8 = (r3 >= 1)
			r9 = (r8 and 1.0 or 0.0)
			r8 = A.EmtMat1Attr[1]
			r10 = A.EmtMat1Attr[2]
			r11 = A.EmtMat1Attr[3]
			r12 = A.EmtMat1Attr[4]
			r13 = A.EmtMat2Attr[1]
			r14 = A.EmtMat2Attr[2]
			r15 = A.EmtMat2Attr[3]
			r16 = A.EmtMat2Attr[4]
			r17 = (r3 >= 0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r3 + 0)
			r3 = (0.0 - r18)
			r19 = fma(r9, r3, r18)
			r3 = fma(r18, (-1), 1)
			r20 = fma(r18, (-1), 1)
			r18 = (r1 * r6)
			r21 = A.ScaleAttr[2]
			r22 = (r1 * r8)
			r23 = fma((-1), r17, 1)
			r24 = fma(r5, K[15], r18)
			r18 = fma((-1), r17, 1)
			r17 = (r1 * r13)
			r1 = fma(r5, r10, r22)
			r22 = fma(r23, r19, r3)
			r3 = fma(r2, K[10], r24)
			r24 = fma(r18, r19, r20)
			r19 = fma(r5, r14, r17)
			r17 = fma(r2, r11, r1)
			K[27] = (r3 + r7)
			r7 = fma(r2, r15, r19)
			K[9] = (r17 + r12)
			r17 = (0.0 - K[27])
			r12 = (r17 + W[17][1])
			K[29] = (r7 + r16)
			r16 = (0.0 - K[9])
			r7 = (r16 + W[17][2])
			r16 = (r12 * r12)
			r17 = (0.0 - K[29])
			r2 = (r17 + W[17][3])
			r17 = fma(r7, r7, r16)
			r16 = fma(r2, r2, r17)
			r17 = rsq(r16)
			K[19] = (r2 * r17)
			K[21] = (r12 * r17)
			K[24] = (r7 * r17)
			r7 = (0.0 - W[1][2])
			r17 = (K[19] * r7)
			r7 = (0.0 - W[1][3])
			r12 = (K[21] * r7)
			r7 = (0.0 - W[1][1])
			r2 = (K[24] * r7)
			r7 = (0.0 - W[1][3])
			r16 = (0.0 - r17)
			r17 = fma(K[24], r7, r16)
			r16 = (0.0 - W[1][1])
			r7 = (0.0 - r12)
			r12 = fma(K[19], r16, r7)
			r7 = (0.0 - W[1][2])
			r16 = (0.0 - r2)
			r2 = fma(K[21], r7, r16)
			r7 = (r17 * r17)
			r16 = fma(r12, r12, r7)
			r7 = fma(r9, 0, r22)
			r22 = fma(r9, 0, r24)
			r9 = fma(r2, r2, r16)
			r16 = (r4 * r7)
			r4 = rsq(r9)
			r9 = (r22 * r21)
			K[26] = (r16 * D[3][2])
			K[16] = (r12 * r4)
			K[13] = (r9 * D[3][3])
			K[12] = (r2 * r4)
			K[11] = (r17 * r4)
			r17 = (K[19] * K[16])
			r4 = (K[21] * K[12])
			r2 = (K[24] * K[11])
			r9 = (0.0 - r17)
			K[25] = fma(K[24], K[12], r9)
			r9 = (0.0 - r4)
			K[17] = fma(K[19], K[11], r9)
			r9 = (0.0 - r2)
			K[23] = fma(K[21], K[16], r9)
			r9 = A.LocalDiffAttr[1]
			r2 = A.LocalDiffAttr[2]
			r4 = A.LocalDiffAttr[3]
			r17 = (r8 * r9)
			r8 = (r13 * r9)
			r13 = (r6 * r9)
			r6 = fma(r10, r2, r17)
			r17 = fma(r14, r2, r8)
			r14 = fma(K[15], r2, r13)
			r13 = fma(r11, r4, r6)
			r11 = fma(r15, r4, r17)
			r17 = fma(K[10], r4, r14)
			K[22] = (0.0 + r13)
			K[18] = (0.0 + r11)
			K[14] = (0.0 + r17)
			r17 = (0.0 - W[17][2])
			r11 = (K[9] + r17)
			r17 = (0.0 - W[17][3])
			r13 = (K[29] + r17)
			K[8] = (0.0 - K[27])
			K[20] = (0.0 - K[9])
			r17 = (0.0 - W[17][1])
			r4 = (K[27] + r17)
			r17 = (r4 * r4)
			r4 = fma(r11, r11, r17)
			r11 = fma(r13, r13, r4)
			r4 = sqrt(r11)
			r11 = mn(r4, 2)
			K[7] = (0.0 - K[29])
			K[28] = (r11 * 0.5)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[26] * r5)
			r5 = (K[13] * r8)
			r8 = (K[11] * r9)
			r7 = (K[16] * r9)
			r6 = fma(K[25], r5, r8)
			r8 = (K[12] * r9)
			r9 = fma(K[17], r5, r7)
			r7 = fma(0.0, K[21], r6)
			r6 = fma(K[23], r5, r8)
			r5 = fma(0.0, K[24], r9)
			r9 = (0.0 + r7)
			r7 = fma(0.0, K[19], r6)
			r6 = (0.0 + r5)
			r5 = (r9 * r9)
			r8 = (0.0 + r7)
			r7 = fma(r6, r6, r5)
			r5 = fma(r8, r8, r7)
			r7 = sqrt(r5)
			r10 = (K[9] + r6)
			r11 = (r7 > 0.0)
			r7 = (K[27] + r9)
			r12 = (K[29] + r8)
			r13 = K[15]
			r14 = K[10]
			r15 = r7
			r16 = r10
			r17 = r12
			if r11 then
				r11 = (K[14] * K[14])
				r18 = rsq(r5)
				r5 = (K[18] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[22], K[22], r11)
				r11 = fma(r5, r5, r20)
				r20 = (r9 * r18)
				r9 = sqrt(r11)
				r21 = (r6 * r18)
				r6 = (r8 * r18)
				r18 = r9
				if r19 then
					r13 = K[22]
				end
				r8 = r13
				if r19 then
					r14 = r5
				end
				r13 = (r9 > 0.0)
				r9 = r14
				if r19 then
					r18 = K[14]
				end
				r14 = r18
				if (not r19) then
					r19 = (K[14] * K[14])
					r18 = A.LocalVecAttr[1]
					r22 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[22], K[22], r19)
					r19 = fma(r5, r5, r24)
					r24 = rsq(r19)
					r19 = (r18 * r18)
					r18 = fma(r22, r22, r19)
					r22 = (K[22] * r24)
					r19 = fma(r23, r23, r18)
					r23 = (K[14] * r24)
					r18 = sqrt(r19)
					r19 = (r5 * r24)
					r24 = (r22 * r18)
					r22 = (r23 * r18)
					r23 = (r19 * r18)
					r8 = r24
					r9 = r23
					r14 = r22
				end
				if r13 then
					r13 = (r8 * 2)
					r8 = rsq(r11)
					r11 = (r9 * 2)
					r9 = (K[14] * r8)
					r22 = (K[22] * r8)
					r23 = (r5 * r8)
					r5 = (r9 * r20)
					r9 = fma(r22, r21, r5)
					r21 = (r14 * 2)
					r14 = fma(r23, r6, r9)
					r23 = fma(r14, r21, r7)
					r21 = fma(r14, r13, r10)
					r10 = fma(r14, r11, r12)
					r15 = r23
					r16 = r21
					r17 = r10
				end
			end
			r10 = (K[8] + r15)
			r15 = (K[20] + r16)
			r16 = (K[7] + r17)
			r17 = fma(K[28], r10, K[27])
			r10 = fma(K[28], r15, K[9])
			r15 = fma(K[28], r16, K[29])
			r16 = (r17 * W[9][1])
			r21 = (r17 * W[11][1])
			r23 = (r17 * W[10][1])
			r14 = (r17 * W[8][1])
			r17 = fma(r10, W[9][2], r16)
			r16 = fma(r10, W[11][2], r21)
			r21 = fma(r10, W[10][2], r23)
			r23 = fma(r10, W[8][2], r14)
			r10 = fma(r15, W[9][3], r17)
			r17 = fma(r15, W[11][3], r16)
			r16 = fma(r15, W[10][3], r21)
			r21 = fma(r15, W[8][3], r23)
			r23 = (r17 + W[11][4])
			r17 = (r10 + W[9][4])
			r10 = (r16 + W[10][4])
			r16 = (r21 + W[8][4])
			r2 = r16
			r3 = r17
			r1 = r10
			r4 = r23
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

