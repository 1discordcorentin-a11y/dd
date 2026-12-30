-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_muzzle__shock1.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r1 < 0.0010000000474974513)
			r12 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r14 = A.EmtMat0Attr[3]
			r15 = A.EmtMat1Attr[1]
			r16 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r18 = ((-0.029146317580716615) * r7)
			r19 = exp2(r18)
			r18 = fma((-49.498363421199251), r19, 49.498363421199251)
			r19 = (0.0 - r18)
			r18 = (r19 + r7)
			r19 = (r18 * 50.000047683761295)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * 0)
			r21 = (r18 * 1)
			r18 = ((-0.029146317580716615) * r7)
			r7 = exp2(r18)
			r18 = fma(r7, (-50.000047683761295), 50.000047683761295)
			r7 = fma(r18, r2, r19)
			r19 = fma(r18, r5, r20)
			r20 = fma(r18, r6, r21)
			r18 = (r1 * (-0.029146317580716615))
			r21 = exp2(r18)
			r18 = fma((-49.498363421199251), r21, 49.498363421199251)
			r21 = (0.0 - r18)
			r18 = (r1 + r21)
			r21 = (r18 * 50.000047683761295)
			r18 = (r21 * 0)
			r21 = (r18 * 0)
			r22 = (r18 * 0)
			r23 = (r18 * 1)
			r18 = (r1 * (-0.029146317580716615))
			r1 = exp2(r18)
			r18 = fma(r1, (-50.000047683761295), 50.000047683761295)
			r1 = fma(r18, r5, r22)
			r22 = fma(r18, r6, r23)
			r23 = fma(r18, r2, r21)
			r21 = r23
			r23 = r1
			r1 = r22
			if r11 then
				r11 = (r2 * r2)
				r22 = fma(r5, r5, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r2)
				r2 = (r22 * r5)
				r5 = (r22 * r6)
				r6 = fma(r11, (-0.0010000000474974513), r7)
				r11 = fma(r2, (-0.0010000000474974513), r19)
				r2 = fma(r5, (-0.0010000000474974513), r20)
				r21 = r6
				r23 = r11
				r1 = r2
			end
			r2 = (0.0 - r21)
			r21 = (r7 + r2)
			r2 = (0.0 - r23)
			r23 = (r19 + r2)
			r2 = (0.0 - r1)
			r1 = (r20 + r2)
			r2 = (r21 * r12)
			r11 = (r21 * r15)
			r6 = (r3 >= 0)
			r5 = (r6 and 1.0 or 0.0)
			r6 = fma(r23, r13, r2)
			r2 = (r21 * r8)
			r21 = fma(r23, r16, r11)
			r11 = fma(r1, r14, r6)
			r6 = fma(r23, r9, r2)
			r2 = fma(r1, r17, r21)
			r21 = (r3 >= 0.20000000298023224)
			r23 = (r21 and 1.0 or 0.0)
			r21 = (0.0 + r11)
			r11 = fma(r1, r10, r6)
			r1 = (0.0 + r2)
			r2 = (r21 * r21)
			r6 = (0.0 + r11)
			r11 = fma(r1, r1, r2)
			r2 = (r3 + (-0.20000000298023224))
			r22 = fma(r5, (-0.30000001192092896), 0.30000001192092896)
			r18 = fma(r6, r6, r11)
			r11 = sqrt(r18)
			r18 = A.ScaleAttr[4]
			r24 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r27 = (r11 < 0.0010000000474974513)
			r11 = (r3 + 0)
			r28 = fma(r11, 3.0500000260770315, 0.30000001192092896)
			r29 = fma(r11, 3.9000000968575463, 0.30000001192092896)
			r11 = fma(r5, (-0.30000001192092896), 0.30000001192092896)
			r30 = (0.0 - r23)
			r31 = fma(r5, r30, r5)
			r5 = (r3 >= 0.20999999344348907)
			r30 = (r5 and 1.0 or 0.0)
			r5 = r21
			r21 = r1
			r1 = r6
			if r27 then
				r27 = (r7 * r8)
				r6 = (r7 * r15)
				r32 = (r7 * r12)
				r33 = fma(r19, r9, r27)
				r27 = fma(r19, r16, r6)
				r6 = fma(r19, r13, r32)
				r32 = fma(r20, r10, r33)
				r33 = fma(r20, r17, r27)
				r27 = fma(r20, r14, r6)
				r6 = (0.0 + r32)
				r32 = (0.0 + r33)
				r33 = (0.0 + r27)
				r5 = r33
				r21 = r32
				r1 = r6
			end
			r6 = (r5 * r5)
			r32 = fma(r29, r31, r22)
			r29 = fma(0, r2, 1.0800000429153442)
			r22 = fma(0, r2, 0.9100000262260437)
			r2 = fma(r28, r31, r11)
			r28 = fma(r7, r18, r24)
			r7 = A.EmtMat0Attr[4]
			r24 = fma(r21, r21, r6)
			r6 = (r3 >= 1)
			r31 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.20999999344348907))
			r3 = fma(r19, r18, r25)
			r19 = A.EmtMat1Attr[4]
			r25 = fma(r20, r18, r26)
			r18 = A.EmtMat2Attr[4]
			r20 = fma(r1, r1, r24)
			r24 = (r28 * r12)
			r12 = rsq(r20)
			r20 = (r28 * r15)
			r15 = (0.0 - r30)
			r26 = fma(r23, r15, r23)
			r23 = (r28 * r8)
			r8 = (0.0 - r31)
			r28 = fma(r30, r8, r30)
			r30 = fma(0.50632907954226569, r6, 1.0800000429153442)
			r8 = fma(r3, r13, r24)
			r24 = A.ScaleAttr[2]
			r13 = fma(r3, r16, r20)
			r16 = fma(r29, r26, r32)
			r32 = fma(r3, r9, r23)
			r23 = fma(0.5316455863336208, r6, 0.9100000262260437)
			r6 = fma(r22, r26, r2)
			r26 = fma(r25, r14, r8)
			K[14] = (r12 * r21)
			K[15] = (r12 * r1)
			r1 = fma(r25, r17, r13)
			K[13] = (r12 * r5)
			r5 = fma(r30, r28, r16)
			K[12] = (r26 + r7)
			r26 = (0.0 - W[16][3])
			r7 = (K[14] * r26)
			r26 = (0.0 - W[16][1])
			r16 = (K[15] * r26)
			r26 = fma(r25, r10, r32)
			K[17] = (r1 + r19)
			r1 = (0.0 - W[16][2])
			r19 = (K[13] * r1)
			r1 = (0.0 - W[17][1])
			r32 = (K[12] + r1)
			r1 = (0.0 - W[16][2])
			r25 = (0.0 - r7)
			r7 = fma(K[15], r1, r25)
			r25 = (0.0 - W[16][3])
			r1 = (0.0 - r16)
			r16 = fma(K[13], r25, r1)
			r1 = fma(r23, r28, r6)
			r23 = fma(r31, 1.4800000190734863, r5)
			K[16] = (r26 + r18)
			r18 = (0.0 - W[17][2])
			r26 = (K[17] + r18)
			r18 = (r7 * r7)
			r5 = (r32 * r32)
			r32 = (0.0 - W[16][1])
			r6 = (0.0 - r19)
			r19 = fma(K[14], r32, r6)
			r32 = fma(r31, 1.3300000429153442, r1)
			r31 = (r23 * r24)
			r24 = fma(r16, r16, r18)
			r18 = fma(r26, r26, r5)
			r5 = (0.0 - W[17][3])
			r26 = (K[16] + r5)
			r5 = (r4 * r32)
			K[11] = (r31 * D[3][3])
			r31 = fma(r19, r19, r24)
			r24 = rsq(r31)
			r31 = fma(r26, r26, r18)
			K[7] = (r5 * D[3][2])
			r5 = sqrt(r31)
			K[8] = (r7 * r24)
			K[9] = (r16 * r24)
			K[10] = (r19 * r24)
			r24 = mn(r5, 3)
			K[18] = (r24 * 0.33333333333333331)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
		r5 = i2f(K[4])
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r6 = i2f(vid)
			r7 = band(f2i(r6), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r6), 2)
			r6 = (r7 ~= 0)
			if r8 then
				r5 = 0.5
			end
			r7 = r5
			if r6 then
				r5 = 0.5
			else
				r5 = 0
			end
			r9 = r5
			if (not r8) then
				r7 = (-0.5)
			end
			if (not r6) then
				r9 = (-0.5)
			end
			r6 = fma(0.5, 0.85000002384185791, r9)
			r9 = fma(0.5, 0, r7)
			r7 = (K[11] * r6)
			r6 = (K[7] * r9)
			r9 = (K[13] * r7)
			r8 = (K[14] * r7)
			r5 = (K[15] * r7)
			r7 = fma(K[8], r6, r9)
			r9 = fma(K[9], r6, r8)
			r8 = fma(K[10], r6, r5)
			r6 = (0.0 + r7)
			r7 = (0.0 + r9)
			r9 = (0.0 + r8)
			r8 = fma(K[18], r6, K[12])
			r6 = fma(K[18], r7, K[17])
			r7 = fma(K[18], r9, K[16])
			r9 = (r8 * W[0][1])
			r5 = (r8 * W[1][1])
			r10 = (r8 * W[2][1])
			r11 = (r8 * W[8][1])
			r12 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r5)
			r5 = fma(r6, W[2][2], r10)
			r10 = (r8 * W[3][1])
			r13 = fma(r6, W[8][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r9)
			r9 = fma(r7, W[2][3], r5)
			r5 = fma(r6, W[3][2], r10)
			r10 = fma(r7, W[8][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = fma(r7, W[3][3], r5)
			r5 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0)
			r12 = (r9 + W[3][4])
			r9 = fma(r11, W[7][2], r5)
			r5 = fma(r11, W[6][2], r14)
			r11 = (r8 * W[11][1])
			r14 = (r8 * W[9][1])
			r8 = fma(r13, W[7][3], r9)
			r9 = fma(r13, W[6][3], r5)
			r13 = fma(r6, W[11][2], r11)
			r11 = fma(r6, W[9][2], r14)
			r14 = (r10 + W[8][4])
			r10 = fma(r12, W[7][4], r8)
			r8 = fma(r12, W[6][4], r9)
			r12 = (1.0 / r10)
			r10 = fma(r7, W[11][3], r13)
			r13 = fma(r7, W[9][3], r11)
			r7 = (r10 + W[11][4])
			r10 = (r13 + W[9][4])
			r13 = (r8 * r12)
			r8 = (r7 * r13)
			r2 = r14
			r4 = r10
			r1 = r8
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

