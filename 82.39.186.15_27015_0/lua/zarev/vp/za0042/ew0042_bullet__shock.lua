-- oink.industries
-- lua source: lua/zarev/vp/za0042/ew0042_bullet__shock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r7 = A.EmtMat2Attr[1]
			r8 = A.EmtMat2Attr[2]
			r9 = A.EmtMat2Attr[3]
			r10 = (r1 + D[2][4])
			r11 = A.EmtMat0Attr[1]
			r12 = A.EmtMat0Attr[2]
			r13 = A.EmtMat0Attr[3]
			r14 = A.EmtMat1Attr[1]
			r15 = A.EmtMat1Attr[2]
			r16 = A.EmtMat1Attr[3]
			r17 = (r1 < 0.0010000000474974513)
			r18 = ((-0.11247471066569367) * r10)
			r19 = exp2(r18)
			r18 = fma((-12.826839130869992), r19, 12.826839130869992)
			r19 = (0.0 - r18)
			r18 = (r19 + r10)
			r19 = (r18 * 13.333335452609928)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = ((-0.11247471066569367) * r10)
			r10 = exp2(r18)
			r18 = fma(r10, (-13.333335452609928), 13.333335452609928)
			r10 = fma(r18, r5, r19)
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
			if r17 then
				r17 = (r5 * r5)
				r22 = fma(r2, r2, r17)
				r17 = fma(r6, r6, r22)
				r22 = rsq(r17)
				r17 = (r22 * r5)
				r5 = (r22 * r2)
				r2 = (r22 * r6)
				r6 = fma(r17, (-0.0010000000474974513), r10)
				r17 = fma(r5, (-0.0010000000474974513), r19)
				r5 = fma(r2, (-0.0010000000474974513), r20)
				r18 = r6
				r23 = r17
				r1 = r5
			end
			r5 = (0.0 - r18)
			r18 = (r10 + r5)
			r5 = (0.0 - r23)
			r23 = (r19 + r5)
			r5 = (r18 * r11)
			r17 = (0.0 - r1)
			r1 = (r20 + r17)
			r17 = (r18 * r14)
			r6 = (r18 * r7)
			r18 = fma(r23, r12, r5)
			r5 = fma(r23, r15, r17)
			r17 = fma(r1, r13, r18)
			r18 = fma(r23, r8, r6)
			r23 = fma(r1, r16, r5)
			r5 = (r3 >= 0)
			r6 = (r5 and 1.0 or 0.0)
			r5 = (0.0 + r17)
			r17 = fma(r1, r9, r18)
			r18 = (0.0 + r23)
			r23 = (r5 * r5)
			r1 = (0.0 + r17)
			r17 = (r3 >= 0.079999998211860657)
			r2 = (r17 and 1.0 or 0.0)
			r17 = (r3 + 0)
			r22 = fma(r18, r18, r23)
			r23 = (r3 + (-0.079999998211860657))
			r21 = fma(r6, (-1), 1)
			r24 = fma(r17, 8.8750006752088826, 1)
			r25 = fma(r1, r1, r22)
			r22 = fma(r6, (-1), 1)
			r26 = sqrt(r25)
			r25 = (0.0 - r2)
			r27 = fma(r6, r25, r6)
			r25 = fma(r17, 8.8750006752088826, 1)
			r17 = A.ScaleAttr[4]
			r6 = fma(5.7500006053596877, r23, 1.7100000381469727)
			r28 = (r3 >= 0.15999999642372131)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(5.7500006053596877, r23, 1.7100000381469727)
			r23 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = (r3 >= 0.27000001072883606)
			r33 = (r32 and 1.0 or 0.0)
			r32 = fma(r25, r27, r22)
			r25 = (r3 + (-0.15999999642372131))
			r22 = (0.0 - r29)
			r34 = fma(r2, r22, r2)
			r2 = fma(r24, r27, r21)
			r27 = (r3 + (-0.27000001072883606))
			r24 = (r26 < 0.0010000000474974513)
			r26 = (0.0 - r33)
			r21 = fma(r29, r26, r29)
			r26 = fma(2.909089923890297, r25, 2.1700000762939453)
			r29 = fma(r6, r34, r32)
			r6 = (r3 >= 0.54000002145767212)
			r32 = (r6 and 1.0 or 0.0)
			r6 = fma(2.909089923890297, r25, 2.1700000762939453)
			r25 = fma(1.0370368898650806, r27, 2.4900000095367432)
			r22 = fma(1.0370368898650806, r27, 2.4900000095367432)
			r27 = fma(r28, r34, r2)
			r2 = fma(r26, r21, r29)
			r29 = (r3 + (-0.54000002145767212))
			r26 = (0.0 - r32)
			r34 = fma(r33, r26, r33)
			r26 = r5
			r5 = r18
			r18 = r1
			if r24 then
				r24 = (r10 * r7)
				r1 = (r10 * r14)
				r33 = (r10 * r11)
				r28 = fma(r19, r8, r24)
				r24 = fma(r19, r15, r1)
				r1 = fma(r19, r12, r33)
				r33 = fma(r20, r9, r28)
				r28 = fma(r20, r16, r24)
				r24 = fma(r20, r13, r1)
				r1 = (0.0 + r33)
				r33 = (0.0 + r28)
				r28 = (0.0 + r24)
				r26 = r28
				r5 = r33
				r18 = r1
			end
			r1 = (r26 * r26)
			r33 = fma(r6, r21, r27)
			r21 = A.EmtMat1Attr[4]
			r6 = fma(r10, r17, r23)
			r10 = A.EmtMat0Attr[4]
			r23 = fma(r5, r5, r1)
			r1 = A.ScaleAttr[2]
			r27 = fma(r19, r17, r30)
			r19 = A.EmtMat2Attr[4]
			r30 = (r6 * r11)
			r11 = fma(r18, r18, r23)
			r23 = (r6 * r14)
			r14 = rsq(r11)
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(r20, r17, r31)
			r20 = fma(r27, r12, r30)
			r12 = fma(0.50000006478766035, r29, 2.7699999809265137)
			r30 = fma(0.50000006478766035, r29, 2.7699999809265137)
			r29 = fma(r25, r34, r2)
			r2 = fma(r22, r34, r33)
			r34 = (0.0 - r3)
			r33 = fma(r32, r34, r32)
			r32 = fma(r27, r15, r23)
			r23 = fma(r11, r13, r20)
			r13 = (r6 * r7)
			K[15] = (r14 * r5)
			r5 = fma(r12, r33, r29)
			r12 = fma(r30, r33, r2)
			r33 = fma(r11, r16, r32)
			K[13] = (r23 + r10)
			K[10] = (r14 * r18)
			r18 = (0.0 - W[16][3])
			r10 = (K[15] * r18)
			r18 = fma(r3, 3, r5)
			r5 = fma(r3, 3, r12)
			r12 = fma(r27, r8, r13)
			K[9] = (r33 + r21)
			r21 = (0.0 - W[17][1])
			r33 = (K[13] + r21)
			K[8] = (r14 * r26)
			r14 = (0.0 - W[16][1])
			r26 = (K[10] * r14)
			r14 = (0.0 - W[16][2])
			r21 = (0.0 - r10)
			r10 = fma(K[10], r14, r21)
			r21 = fma(r11, r9, r12)
			r12 = (0.0 - W[17][2])
			r9 = (K[9] + r12)
			r12 = (r33 * r33)
			r33 = (0.0 - W[16][2])
			r11 = (K[8] * r33)
			r33 = (0.0 - W[16][3])
			r14 = (0.0 - r26)
			r26 = fma(K[8], r33, r14)
			r14 = (r10 * r10)
			K[7] = (r21 + r19)
			r19 = (r5 * r1)
			r5 = fma(r9, r9, r12)
			r9 = (0.0 - W[16][1])
			r12 = (0.0 - r11)
			r11 = fma(K[15], r9, r12)
			r12 = fma(r26, r26, r14)
			r14 = (0.0 - W[17][3])
			r9 = (K[7] + r14)
			r14 = (r4 * r18)
			K[17] = (r19 * D[3][3])
			r19 = fma(r11, r11, r12)
			r12 = fma(r9, r9, r5)
			r9 = rsq(r19)
			r19 = sqrt(r12)
			K[14] = (r14 * D[3][2])
			K[18] = (r10 * r9)
			K[12] = (r26 * r9)
			K[11] = (r11 * r9)
			r9 = mn(r19, 3)
			K[16] = (r9 * 0.33333333333333331)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r8 = (r6 ~= 0)
			r6 = r5
			if r7 then
				r6 = 0.5
			end
			r5 = r6
			if r8 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r5 = (-0.5)
			end
			if (not r8) then
				r9 = (-0.5)
			end
			r8 = fma(0.5, 0.89999997615814209, r9)
			r9 = fma(0.5, 0, r5)
			r5 = (K[17] * r8)
			r8 = (K[8] * r5)
			r7 = (K[14] * r9)
			r9 = (K[15] * r5)
			r6 = (K[10] * r5)
			r5 = fma(K[18], r7, r8)
			r8 = fma(K[12], r7, r9)
			r9 = fma(K[11], r7, r6)
			r7 = (0.0 + r5)
			r5 = (0.0 + r8)
			r8 = fma(K[16], r7, K[13])
			r7 = (0.0 + r9)
			r9 = fma(K[16], r5, K[9])
			r5 = (r8 * W[11][1])
			r6 = (r8 * W[10][1])
			r10 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = fma(K[16], r7, K[7])
			r7 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r11)
			r9 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[10][3], r5)
			r5 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[8][3], r10)
			r10 = (r9 + W[11][4])
			r9 = (r7 + W[10][4])
			r7 = (r5 + W[9][4])
			r5 = (r6 + W[8][4])
			r4 = r5
			r3 = r7
			r1 = r9
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

