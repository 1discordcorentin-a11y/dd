-- oink.industries
-- lua source: lua/zarev/vp/za0183/ew0183_attack__shock_copy3.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r5 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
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
			r18 = ((-0.11247471066569367) * r7)
			r19 = exp2(r18)
			r18 = fma((-12.826839130869992), r19, 12.826839130869992)
			r19 = (0.0 - r18)
			r18 = (r19 + r7)
			r19 = (r18 * 13.333335452609928)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = ((-0.11247471066569367) * r7)
			r7 = exp2(r18)
			r18 = fma(r7, (-13.333335452609928), 13.333335452609928)
			r7 = fma(r18, r5, r19)
			r19 = fma(r18, r2, r20)
			r20 = fma(r18, r6, r21)
			r18 = (r1 * (-0.11247471066569367))
			r21 = exp2(r18)
			r18 = fma((-12.826839130869992), r21, 12.826839130869992)
			r21 = (0.0 - r18)
			r18 = (r1 + r21)
			r21 = (r18 * 13.333335452609928)
			r18 = (r21 * 0)
			r21 = (r18 * 0)
			r22 = (r18 * (-1))
			r23 = (r18 * 0)
			r18 = (r1 * (-0.11247471066569367))
			r1 = exp2(r18)
			r18 = fma(r1, (-13.333335452609928), 13.333335452609928)
			r1 = fma(r18, r2, r22)
			r22 = fma(r18, r6, r23)
			r23 = fma(r18, r5, r21)
			r18 = r23
			r23 = r1
			r1 = r22
			if r11 then
				r11 = (r5 * r5)
				r22 = fma(r2, r2, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r5)
				r5 = (r22 * r2)
				r2 = (r22 * r6)
				r22 = fma(r11, (-0.0010000000474974513), r7)
				r11 = fma(r5, (-0.0010000000474974513), r19)
				r5 = fma(r2, (-0.0010000000474974513), r20)
				r18 = r22
				r23 = r11
				r1 = r5
			end
			r5 = (0.0 - r18)
			r18 = (r7 + r5)
			r5 = (0.0 - r23)
			r23 = (r19 + r5)
			r5 = (0.0 - r1)
			r1 = (r20 + r5)
			r5 = (r18 * r12)
			r11 = (r18 * r15)
			r22 = fma(r23, r13, r5)
			r5 = (r18 * r8)
			r18 = fma(r23, r16, r11)
			r11 = fma(r1, r14, r22)
			r22 = fma(r23, r9, r5)
			r23 = fma(r1, r17, r18)
			r18 = (r3 + (-0.079999998211860657))
			r5 = (0.0 + r11)
			r11 = fma(r1, r10, r22)
			r22 = (0.0 + r23)
			r23 = (r5 * r5)
			r1 = (0.0 + r11)
			r11 = fma(r22, r22, r23)
			r23 = fma(r1, r1, r11)
			r11 = sqrt(r23)
			r23 = (r11 < 0.0010000000474974513)
			r11 = (r3 + 0)
			r2 = (r3 >= 0)
			r6 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0.079999998211860657)
			r21 = (r2 and 1.0 or 0.0)
			r2 = fma(r11, 8.8750006752088826, 1)
			r24 = fma(r11, 8.8750006752088826, 1)
			r11 = (r3 >= 0.15999999642372131)
			r25 = (r11 and 1.0 or 0.0)
			r11 = fma(r6, (-1), 1)
			r26 = fma(r6, (-1), 1)
			r27 = (0.0 - r21)
			r28 = fma(r6, r27, r6)
			r27 = r5
			r5 = r22
			r22 = r1
			if r23 then
				r23 = (r7 * r8)
				r1 = (r7 * r15)
				r6 = (r7 * r12)
				r29 = fma(r19, r9, r23)
				r23 = fma(r19, r16, r1)
				r1 = fma(r19, r13, r6)
				r6 = fma(r20, r10, r29)
				r29 = fma(r20, r17, r23)
				r23 = fma(r20, r14, r1)
				r1 = (0.0 + r6)
				r6 = (0.0 + r29)
				r29 = (0.0 + r23)
				r27 = r29
				r5 = r6
				r22 = r1
			end
			r1 = (r27 * r27)
			r6 = (r3 + (-0.15999999642372131))
			r29 = fma(5.7500006053596877, r18, 1.7100000381469727)
			r23 = fma(5.7500006053596877, r18, 1.7100000381469727)
			r18 = fma(r2, r28, r11)
			r11 = (r3 >= 0.27000001072883606)
			r2 = (r11 and 1.0 or 0.0)
			r11 = fma(r5, r5, r1)
			r1 = (0.0 - r25)
			r30 = fma(r21, r1, r21)
			r1 = fma(r24, r28, r26)
			r28 = fma(2.909089923890297, r6, 2.1700000762939453)
			r26 = fma(2.909089923890297, r6, 2.1700000762939453)
			r6 = (r3 + (-0.27000001072883606))
			r24 = fma(r22, r22, r11)
			r11 = fma(r23, r30, r18)
			r23 = rsq(r24)
			r24 = (0.0 - r2)
			r18 = fma(r25, r24, r25)
			r25 = fma(r29, r30, r1)
			r29 = fma(1.0370368898650806, r6, 2.4900000095367432)
			r1 = (r3 >= 0.54000002145767212)
			r30 = (r1 and 1.0 or 0.0)
			r1 = fma(1.0370368898650806, r6, 2.4900000095367432)
			r6 = A.ScaleAttr[4]
			r24 = (r3 + (-0.54000002145767212))
			r21 = fma(r28, r18, r11)
			r28 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = fma(r26, r18, r25)
			r26 = (0.0 - r30)
			r25 = fma(r2, r26, r2)
			r26 = fma(0.50000006478766035, r24, 2.7699999809265137)
			K[9] = (r23 * r5)
			r5 = fma(0.50000006478766035, r24, 2.7699999809265137)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = A.ScaleAttr[2]
			K[15] = (r23 * r22)
			r22 = fma(r1, r25, r32)
			r32 = fma(r29, r25, r21)
			r25 = (0.0 - W[16][3])
			r29 = (K[9] * r25)
			K[10] = (r23 * r27)
			r27 = (0.0 - r3)
			r23 = fma(r30, r27, r30)
			r30 = (0.0 - W[16][1])
			r27 = (K[15] * r30)
			r30 = (0.0 - W[16][2])
			r25 = (0.0 - r29)
			r29 = fma(K[15], r30, r25)
			r30 = (0.0 - W[16][2])
			r25 = (K[10] * r30)
			r30 = fma(r5, r23, r22)
			r22 = fma(r26, r23, r32)
			r32 = (0.0 - W[16][3])
			r26 = (0.0 - r27)
			r27 = fma(K[10], r32, r26)
			r26 = (r29 * r29)
			r32 = fma(r3, 3, r30)
			r30 = fma(r3, 3, r22)
			r3 = fma(r7, r6, r28)
			r28 = A.EmtMat0Attr[4]
			r7 = (0.0 - W[16][1])
			r22 = (0.0 - r25)
			r25 = fma(K[9], r7, r22)
			r7 = fma(r27, r27, r26)
			r26 = fma(r19, r6, r11)
			r11 = A.EmtMat1Attr[4]
			r19 = (r32 * r24)
			r32 = (r3 * r12)
			r12 = (r4 * r30)
			r30 = fma(r25, r25, r7)
			r7 = rsq(r30)
			K[11] = (r19 * D[3][3])
			r19 = fma(r20, r6, r31)
			r31 = A.EmtMat2Attr[4]
			r6 = (r3 * r15)
			r15 = fma(r26, r13, r32)
			K[16] = (r12 * D[3][2])
			r12 = (r3 * r8)
			r8 = fma(r26, r16, r6)
			r16 = fma(r19, r14, r15)
			K[14] = (r29 * r7)
			r29 = fma(r26, r9, r12)
			r9 = fma(r19, r17, r8)
			K[12] = (r16 + r28)
			K[8] = (r27 * r7)
			r27 = fma(r19, r10, r29)
			K[17] = (r25 * r7)
			K[7] = (r9 + r11)
			K[13] = (r27 + r31)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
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
			r5 = fma(0.5, 0.69999998807907104, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[11] * r5)
			r5 = (K[16] * r9)
			r9 = (r8 * K[10])
			r7 = (r8 * K[9])
			r6 = fma(r5, K[14], r9)
			r9 = (r8 * K[15])
			r8 = fma(r5, K[8], r7)
			r7 = (r6 + K[12])
			r6 = fma(r5, K[17], r9)
			r9 = (r8 + K[7])
			r8 = (0.0 + r7)
			r7 = (r6 + K[13])
			r6 = (0.0 + r9)
			r9 = (r8 * W[0][1])
			r5 = (r8 * W[1][1])
			r10 = (r8 * W[8][1])
			r11 = (0.0 + r7)
			r7 = (r8 * W[2][1])
			r12 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r5)
			r5 = (r8 * W[3][1])
			r13 = fma(r6, W[2][2], r7)
			r7 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r9)
			r9 = fma(r11, W[2][3], r13)
			r13 = (r7 + W[0][4])
			r7 = fma(r6, W[3][2], r5)
			r5 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = (r13 * W[7][1])
			r14 = fma(r11, W[3][3], r7)
			r7 = (r13 * W[6][1])
			r13 = (r12 + 0.15000000596046448)
			r12 = fma(r5, W[7][2], r9)
			r9 = (r8 * W[9][1])
			r15 = (r14 + W[3][4])
			r14 = fma(r5, W[6][2], r7)
			r5 = (r8 * W[11][1])
			r8 = fma(r13, W[7][3], r12)
			r12 = fma(r6, W[9][2], r9)
			r9 = fma(r13, W[6][3], r14)
			r14 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[8][2], r10)
			r6 = fma(r15, W[7][4], r8)
			r8 = fma(r11, W[9][3], r12)
			r12 = (1.0 / r6)
			r6 = fma(r15, W[6][4], r9)
			r15 = fma(r11, W[11][3], r14)
			r14 = fma(r11, W[8][3], r5)
			r11 = (r8 + W[9][4])
			r8 = (r15 + W[11][4])
			r15 = (r14 + W[8][4])
			r14 = (r6 * r12)
			r12 = (r14 * r8)
			r4 = r15
			r3 = r11
			r1 = r12
			r2 = r8
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

