-- oink.industries
-- lua source: lua/zarev/vp/za0605/ew0605_bullet__emit_line.lua
local H = ...
local band = H.band
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r1 = A.LocalDiffAttr[1]
			r5 = A.LocalDiffAttr[2]
			r2 = A.LocalDiffAttr[3]
			r7 = A.EmtMat2Attr[1]
			r8 = A.EmtMat2Attr[2]
			r9 = A.EmtMat2Attr[3]
			r10 = A.EmtMat0Attr[1]
			r11 = A.EmtMat0Attr[2]
			r12 = A.EmtMat0Attr[3]
			r13 = A.EmtMat1Attr[1]
			r14 = A.EmtMat1Attr[2]
			r15 = A.EmtMat1Attr[3]
			r16 = (r1 * r7)
			r17 = (r1 * r10)
			r18 = fma(r5, r8, r16)
			r16 = (r1 * r13)
			r1 = fma(r5, r11, r17)
			r17 = fma(r2, r9, r18)
			r18 = fma(r5, r14, r16)
			r16 = fma(r2, r12, r1)
			r1 = (0.0 + r17)
			r17 = fma(r2, r15, r18)
			K[25] = (0.0 + r16)
			K[16] = (r1 + 9.99999997E-07)
			K[13] = (0.0 + r17)
			r17 = (K[25] * K[25])
			r1 = (r3 >= 0)
			r16 = (r1 and 1.0 or 0.0)
			r1 = fma(K[13], K[13], r17)
			r17 = (r3 + 0)
			r2 = (r3 >= 0.14000000059604645)
			r18 = (r2 and 1.0 or 0.0)
			K[28] = fma(K[16], K[16], r1)
			r1 = fma(r16, 0, 0)
			r2 = rsq(K[28])
			r5 = fma(r16, 0, 0)
			r19 = fma(r17, 6.8571426746796593, 0)
			r20 = (0.0 - r18)
			r21 = fma(r16, r20, r16)
			r20 = (r3 + (-0.14000000059604645))
			r16 = (r3 >= 0.80000001192092896)
			r22 = (r16 and 1.0 or 0.0)
			r16 = fma(r17, 6.8571426746796593, 0)
			r17 = fma(r19, r21, r5)
			r19 = (r3 >= 1)
			r5 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.80000001192092896))
			r3 = fma(r20, (-0.25757568813278992), 0.95999997854232788)
			r23 = A.ScaleAttr[2]
			K[11] = (K[13] * r2)
			r24 = (0.0 - r22)
			r25 = fma(r18, r24, r18)
			r18 = fma(r20, (-0.25757568813278992), 0.95999997854232788)
			r20 = fma(r16, r21, r1)
			K[17] = (K[16] * r2)
			r21 = (0.0 - r5)
			r16 = fma(r22, r21, r22)
			r21 = (0.0 - W[16][3])
			r22 = (K[11] * r21)
			r21 = fma(r3, r25, r17)
			r17 = fma(r19, (-3.7000003241002752), 0.79000002145767212)
			r3 = fma(r19, (-3.7000003241002752), 0.79000002145767212)
			r19 = fma(r18, r25, r20)
			K[12] = (K[25] * r2)
			r2 = (0.0 - W[16][1])
			r20 = (K[17] * r2)
			r2 = (0.0 - W[16][2])
			r18 = (0.0 - r22)
			r22 = fma(K[17], r2, r18)
			r2 = fma(r17, r16, r21)
			r21 = fma(r3, r16, r19)
			r16 = (0.0 - W[16][2])
			r3 = (K[12] * r16)
			r16 = (0.0 - W[16][3])
			r19 = (0.0 - r20)
			r20 = fma(K[12], r16, r19)
			r16 = (r22 * r22)
			r19 = fma(r5, 0.05000000074505806, r2)
			r2 = fma(r5, 0.05000000074505806, r21)
			r5 = (0.0 - W[16][1])
			r21 = (0.0 - r3)
			r3 = fma(K[11], r5, r21)
			r5 = fma(r20, r20, r16)
			r16 = (r19 * r23)
			r19 = (r6 * r2)
			r6 = fma(r3, r3, r5)
			K[21] = (r16 * D[3][3])
			r16 = rsq(r6)
			K[20] = (r19 * D[3][2])
			K[14] = (r22 * r16)
			r22 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			K[7] = (r20 * r16)
			K[27] = (r3 * r16)
			r3 = (r7 * r22)
			r7 = (r10 * r22)
			r10 = (r13 * r22)
			r13 = fma(r8, r19, r3)
			r8 = fma(r14, r19, r10)
			r10 = fma(r11, r19, r7)
			r11 = fma(r15, r6, r8)
			r15 = fma(r12, r6, r10)
			r12 = fma(r9, r6, r13)
			K[15] = (r15 + D[4][4])
			K[19] = (r11 + D[5][4])
			K[18] = (r12 + D[6][4])
			r12 = (0.0 - W[17][1])
			r11 = (K[15] + r12)
			r12 = (0.0 - W[17][2])
			r15 = (K[19] + r12)
			K[8] = (0.0 - K[15])
			r12 = (r11 * r11)
			r11 = (0.0 - W[17][3])
			r9 = (K[18] + r11)
			r11 = fma(r15, r15, r12)
			r12 = (3 * r4)
			r4 = trunc(r12)
			K[24] = toint(r4)
			r4 = fma(r9, r9, r11)
			r11 = sqrt(r4)
			K[10] = (r11 > 8)
			r4 = mn(r11, 8)
			K[23] = (r4 * 0.125)
			K[26] = (0.0 - K[19])
			K[9] = r11
			if K[10] then
				r4 = mx(r11, 10)
				K[9] = r4
			end
			K[22] = (0.0 - K[18])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r8 = (K[21] * r5)
			r5 = (K[20] * r9)
			r9 = (K[12] * r8)
			r7 = (K[11] * r8)
			r6 = (K[17] * r8)
			r8 = fma(r5, K[14], r9)
			r10 = fma(r5, K[7], r7)
			r7 = fma(r5, K[27], r6)
			r6 = (0.0 + r8)
			r8 = (0.0 + r10)
			r10 = (0.0 + r7)
			r7 = (r6 * r6)
			r5 = fma(r8, r8, r7)
			r7 = fma(r10, r10, r5)
			r5 = sqrt(r7)
			r11 = (r5 > 0.0)
			r5 = (r6 + K[15])
			r12 = (r8 + K[19])
			r13 = (r10 + K[18])
			r14 = r9
			r9 = K[25]
			r15 = K[13]
			r16 = K[16]
			r17 = r5
			r18 = r12
			r19 = K[28]
			r20 = r13
			if r11 then
				r11 = (0.0 < D[2][4])
				r21 = sqrt(K[28])
				r22 = rsq(r7)
				r19 = r21
				if r11 then
					r14 = D[2][4]
				end
				r7 = (r21 > 0.0)
				r21 = r14
				if r11 then
					r23 = (1.0 / r14)
					r21 = r23
				end
				r23 = (r6 * r22)
				r6 = (r8 * r22)
				r8 = (r10 * r22)
				if r11 then
					r22 = (K[25] * r21)
					r9 = r22
				end
				r22 = r9
				if r11 then
					r9 = (K[13] * r21)
					r15 = r9
				end
				r9 = r15
				if r11 then
					r15 = (K[16] * r21)
					r16 = r15
				end
				r15 = r16
				if (not r11) then
					r11 = A.LocalVecAttr[1]
					r16 = A.LocalVecAttr[2]
					r21 = A.LocalVecAttr[3]
					r10 = A.ScaleAttr[4]
					r14 = (r11 * r11)
					r11 = fma(r16, r16, r14)
					r14 = fma(r21, r21, r11)
					r11 = sqrt(r14)
					r14 = (K[12] * r11)
					r21 = (K[11] * r11)
					r16 = (K[17] * r11)
					r11 = (r14 * r10)
					r14 = (r21 * r10)
					r21 = (r16 * r10)
					r22 = r11
					r9 = r14
					r15 = r21
				end
				if r7 then
					r7 = (K[12] * r23)
					r23 = (r22 * 3)
					r22 = (r9 * 3)
					r9 = (r15 * 3)
					r15 = fma(K[11], r6, r7)
					r6 = fma(K[17], r8, r15)
					r8 = fma(r6, r23, r5)
					r23 = fma(r6, r22, r12)
					r22 = fma(r6, r9, r13)
					r17 = r8
					r18 = r23
					r20 = r22
				end
			end
			r22 = (K[8] + r17)
			r17 = (K[26] + r18)
			r18 = r19
			r19 = i2f(K[24])
			if K[10] then
				r18 = 10
			end
			r23 = K[9]
			if K[10] then
				r8 = (1.0 / r18)
				r19 = r8
			end
			r8 = fma(K[23], r22, K[15])
			r18 = fma(K[23], r17, K[19])
			r13 = r8
			r8 = r18
			if K[10] then
				r18 = (K[9] * r19)
				r23 = r18
			end
			r18 = (K[22] + r20)
			if K[10] then
				r20 = fma(r22, r23, K[15])
				r13 = r20
			end
			if K[10] then
				r20 = fma(r17, r23, K[19])
				r8 = r20
			end
			r20 = fma(K[23], r18, K[18])
			r17 = r20
			if K[10] then
				r20 = fma(r18, r23, K[18])
				r17 = r20
			end
			r20 = (r13 * W[11][1])
			r23 = (r13 * W[10][1])
			r18 = (r13 * W[9][1])
			r22 = (r13 * W[8][1])
			r13 = fma(r8, W[11][2], r20)
			r20 = fma(r8, W[10][2], r23)
			r23 = fma(r8, W[9][2], r18)
			r18 = fma(r8, W[8][2], r22)
			r8 = fma(r17, W[11][3], r13)
			r13 = fma(r17, W[10][3], r20)
			r20 = fma(r17, W[9][3], r23)
			r23 = fma(r17, W[8][3], r18)
			r17 = (r8 + W[11][4])
			r8 = (r13 + W[10][4])
			r13 = (r20 + W[9][4])
			r20 = (r23 + W[8][4])
			r2 = r20
			r4 = r13
			r1 = r8
			r3 = r17
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

