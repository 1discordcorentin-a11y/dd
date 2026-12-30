-- oink.industries
-- lua source: lua/zarev/vp/za0605/ew0605_bullet__sub_kira.lua
local H = ...
local abs = H.abs
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r2 = (r1 + 0)
			r5 = (r4 * 0)
			r6 = fma(r2, 0.10000000000000001, r5)
			r5 = mn(0.0, r4)
			r2 = (r6 * 6.28318548)
			r7 = floor(r6)
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			r8 = cos(r2)
			r2 = A.ScaleAttr[1]
			r9 = (0.0 - r7)
			r7 = (r6 + r9)
			r6 = fma(r8, 0.5, 0.5)
			r8 = (r7 >= 0.5)
			r9 = (r8 and 1.0 or 0.0)
			r8 = fma(r7, (-0.5), 1.0)
			r7 = fma(r6, (-0.5), 1.0)
			r6 = fma(r9, (-0.5), 0.5)
			r9 = abs(r8)
			r8 = (r9 + (-0.0))
			r9 = (r7 * 1)
			r7 = (0.0 - r6)
			r6 = (r7 + 1.0)
			r7 = fma(0, r8, r9)
			r8 = (r5 + r2)
			r2 = abs(r6)
			r6 = (r2 + (-0.0))
			r2 = fma(0, r6, r7)
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r9 = A.EmtMat1Attr[1]
			r10 = A.EmtMat1Attr[2]
			r11 = A.EmtMat1Attr[3]
			r12 = A.EmtMat1Attr[4]
			r13 = A.EmtMat2Attr[1]
			r14 = A.EmtMat2Attr[2]
			r15 = A.EmtMat2Attr[3]
			r16 = A.EmtMat2Attr[4]
			r17 = A.EmtMat0Attr[1]
			r18 = A.EmtMat0Attr[2]
			r19 = A.EmtMat0Attr[3]
			r20 = A.EmtMat0Attr[4]
			r21 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r23 = (r6 * r9)
			r9 = (r6 * r13)
			r13 = fma(r7, r10, r23)
			r23 = (r6 * r17)
			r6 = (r4 * 2.0)
			r17 = fma(r7, r14, r9)
			r14 = floor(r6)
			r6 = fma(r7, r18, r23)
			r7 = (r21 * 2.0)
			r23 = (r3 + 0)
			r18 = floor(r7)
			r7 = (r22 * 2.0)
			r9 = fma(r5, r11, r13)
			r13 = fma(r5, r15, r17)
			r15 = (r14 < 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = fma(r5, r19, r6)
			r5 = (r14 > 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = floor(r7)
			r7 = fma(r23, 0.43999999761581421, 0.56000000238418579)
			K[13] = (r13 + r16)
			r16 = (r18 < 0.0)
			r13 = (r16 and 1.0 or 0.0)
			r16 = (r4 + r21)
			r19 = (r18 > 0.0)
			r18 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r17)
			r17 = (r19 + r14)
			r14 = (r4 + r22)
			r19 = (r21 + r22)
			K[9] = (r9 + r12)
			r9 = (0.0 - r13)
			r13 = (r9 + r18)
			K[7] = (r15 + r20)
			r20 = (r5 < 0.0)
			r15 = (r20 and 1.0 or 0.0)
			r20 = fma(r14, 0.5, (-0.5))
			r14 = (r5 > 0.0)
			r5 = (r14 and 1.0 or 0.0)
			r14 = fma(r23, 0.43999999761581421, 0.56000000238418579)
			r23 = fma(r16, 0.5, (-0.5))
			r16 = (r3 >= 0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r15)
			r15 = (r16 + r5)
			r5 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = (r20 * 0)
			r20 = fma(r19, 0.5, (-0.5))
			r19 = (r23 * 0)
			r23 = fma(r18, (-0.56000000238418579), 0.56000000238418579)
			r6 = (0.0 - r3)
			r11 = fma(r18, r6, r18)
			r6 = (r17 * 0)
			r17 = fma(r18, (-0.56000000238418579), 0.56000000238418579)
			r18 = fma(r12, 2.0, 0)
			r12 = (r20 * 0)
			r20 = fma(r7, r11, r23)
			r7 = fma(r19, 2.0, 0)
			r19 = fma(r14, r11, r17)
			r11 = (r18 * r6)
			r17 = (r13 * 0)
			r13 = fma(r12, 2.0, 0)
			r12 = (r15 * 0)
			r15 = (r6 * r9)
			r6 = fma(r3, 1, r20)
			r20 = fma(r3, 1, r19)
			r19 = (r7 * r17)
			r3 = (r13 * r12)
			r14 = (r17 * r5)
			r17 = fma(r15, (-2.0), r9)
			r15 = A.ScaleAttr[2]
			r9 = (r22 + (-0.5))
			r22 = (r12 * r16)
			r12 = fma(r19, (-2.0), r7)
			r7 = fma(r14, (-2.0), r5)
			r5 = (r4 + (-0.5))
			r4 = fma(r9, 0, r17)
			r9 = fma(r22, (-2.0), r16)
			r16 = (r21 + (-0.5))
			r21 = fma(r3, (-2.0), r13)
			r3 = (0.0 - W[17][1])
			r13 = (K[7] + r3)
			r3 = fma(r5, 0, r7)
			r5 = fma(r11, (-2.0), r18)
			r11 = fma(r16, 0, r9)
			r9 = (r2 * D[3][2])
			r16 = (r2 * D[3][3])
			r2 = (0.0 - W[17][2])
			r18 = (K[9] + r2)
			r2 = (r13 * r13)
			r13 = fma(r12, r1, r3)
			r12 = fma(r21, r1, r11)
			r11 = fma(r5, r1, r4)
			r4 = (r6 * r9)
			r9 = (r20 * r16)
			r20 = fma(r18, r18, r2)
			r2 = cos(r13)
			K[20] = (r8 * r4)
			r4 = sin(r12)
			r8 = sin(r13)
			K[14] = (r9 * r15)
			r15 = cos(r12)
			r12 = (0.0 - W[17][3])
			r9 = (K[13] + r12)
			r12 = cos(r11)
			r18 = sin(r11)
			r11 = fma(r9, r9, r20)
			r20 = sqrt(r11)
			r11 = (r2 * r4)
			r9 = (r8 * r4)
			r4 = (r2 * r15)
			K[17] = (r12 * r2)
			K[16] = (r12 * r15)
			r2 = (r8 * r15)
			K[19] = (0.0 - r18)
			K[12] = (r12 * r8)
			K[11] = fma(r18, r4, r9)
			K[10] = (r20 > 8)
			r9 = (0.0 - r11)
			K[8] = fma(r18, r2, r9)
			r2 = mn(r20, 8)
			r9 = r13
			r13 = r20
			if K[10] then
				r9 = 20
			end
			r18 = r9
			if K[10] then
				r11 = (1.0 / r9)
				r18 = r11
			end
			if K[10] then
				r11 = mx(r20, 20)
				r13 = r11
			end
			K[15] = (r2 * 0.125)
			if K[10] then
				K[18] = (r13 * r18)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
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
			r5 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[20] * r9)
			r9 = (K[14] * r5)
			r5 = (r9 * K[19])
			r7 = (r9 * K[17])
			r6 = fma(r8, K[16], r5)
			r5 = (r9 * K[12])
			r9 = fma(r8, K[11], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[8], r5)
			r8 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r5 = (r7 * W[13][1])
			r10 = (0.0 + r6)
			r6 = (r7 * W[14][1])
			r7 = r6
			r11 = fma(r8, W[12][2], r9)
			r9 = fma(r8, W[13][2], r5)
			r5 = fma(r8, W[14][2], r6)
			r8 = fma(r10, W[12][3], r11)
			r11 = fma(r10, W[13][3], r9)
			if K[10] then
				r7 = K[18]
			end
			r9 = fma(r10, W[14][3], r5)
			r10 = (r8 + W[12][4])
			r8 = (r11 + W[13][4])
			r11 = (r9 + W[14][4])
			r9 = fma(r10, K[15], K[7])
			r5 = r9
			if K[10] then
				r9 = fma(r10, r7, K[7])
				r5 = r9
			end
			r9 = fma(r8, K[15], K[9])
			r10 = f2i(r9)
			if K[10] then
				r9 = fma(r8, r7, K[9])
				r10 = f2i(r9)
			end
			r9 = fma(r11, K[15], K[13])
			r8 = f2i(r9)
			if K[10] then
				r9 = fma(r11, r7, K[13])
				r8 = f2i(r9)
			end
			r9 = (r5 * W[10][1])
			r7 = (r5 * W[11][1])
			r11 = (r5 * W[9][1])
			r6 = (r5 * W[8][1])
			r5 = fma(i2f(r10), W[10][2], r9)
			r9 = fma(i2f(r10), W[11][2], r7)
			r7 = fma(i2f(r10), W[9][2], r11)
			r11 = fma(i2f(r10), W[8][2], r6)
			r10 = fma(i2f(r8), W[10][3], r5)
			r5 = fma(i2f(r8), W[11][3], r9)
			r9 = fma(i2f(r8), W[9][3], r7)
			r7 = fma(i2f(r8), W[8][3], r11)
			r11 = (r10 + W[10][4])
			r10 = (r5 + W[11][4])
			r5 = (r9 + W[9][4])
			r9 = (r7 + W[8][4])
			r2 = r9
			r4 = r5
			r1 = r11
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

