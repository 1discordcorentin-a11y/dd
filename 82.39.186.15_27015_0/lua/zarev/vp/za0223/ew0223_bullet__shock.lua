-- oink.industries
-- lua source: lua/zarev/vp/za0223/ew0223_bullet__shock.lua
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
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.EmtMat0Attr[1]
			r12 = A.EmtMat0Attr[2]
			r13 = A.EmtMat0Attr[3]
			r14 = A.EmtMat1Attr[1]
			r15 = A.EmtMat1Attr[2]
			r16 = A.EmtMat1Attr[3]
			r17 = (r1 < 0.0010000000474974513)
			r18 = ((-0.014499555797527194) * r7)
			r19 = exp2(r18)
			r18 = fma((-99.499256401085219), r19, 99.499256401085219)
			r19 = (0.0 - r18)
			r18 = (r19 + r7)
			r19 = (r18 * 100.00009536752259)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = ((-0.014499555797527194) * r7)
			r7 = exp2(r18)
			r18 = fma(r7, (-100.00009536752259), 100.00009536752259)
			r7 = fma(r18, r5, r19)
			r19 = fma(r18, r2, r20)
			r20 = fma(r18, r6, r21)
			r21 = (r1 * (-0.014499555797527194))
			r18 = exp2(r21)
			r21 = fma((-99.499256401085219), r18, 99.499256401085219)
			r18 = (0.0 - r21)
			r21 = (r1 + r18)
			r18 = (r21 * 100.00009536752259)
			r21 = (r18 * 0)
			r18 = (r21 * 0)
			r22 = (r21 * (-1))
			r23 = (r21 * 0)
			r21 = (r1 * (-0.014499555797527194))
			r1 = exp2(r21)
			r21 = fma(r1, (-100.00009536752259), 100.00009536752259)
			r1 = fma(r21, r2, r22)
			r22 = fma(r21, r6, r23)
			r23 = fma(r21, r5, r18)
			r21 = r23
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
				r6 = fma(r17, (-0.0010000000474974513), r7)
				r17 = fma(r5, (-0.0010000000474974513), r19)
				r5 = fma(r2, (-0.0010000000474974513), r20)
				r21 = r6
				r23 = r17
				r1 = r5
			end
			r5 = (0.0 - r21)
			r21 = (r7 + r5)
			r5 = (0.0 - r23)
			r23 = (r19 + r5)
			r5 = (r21 * r11)
			r17 = (r21 * r8)
			r6 = (r21 * r14)
			r21 = (0.0 - r1)
			r1 = (r20 + r21)
			r21 = fma(r23, r12, r5)
			r5 = fma(r23, r15, r6)
			r6 = fma(r1, r13, r21)
			r21 = fma(r23, r9, r17)
			r23 = fma(r1, r16, r5)
			r5 = (0.0 + r6)
			r6 = fma(r1, r10, r21)
			r1 = (0.0 + r23)
			r23 = (r5 * r5)
			r21 = (0.0 + r6)
			r6 = fma(r1, r1, r23)
			r23 = (r3 >= 0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = fma(r21, r21, r6)
			r6 = sqrt(r23)
			r23 = (r3 >= 0.079999998211860657)
			r2 = (r23 and 1.0 or 0.0)
			r23 = (r3 + 0)
			r22 = fma(r17, (-1), 1)
			r18 = fma(r17, (-1), 1)
			r24 = (0.0 - r2)
			r25 = fma(r17, r24, r17)
			r24 = fma(r23, 8.8750006752088826, 1)
			r17 = (r3 + (-0.079999998211860657))
			r26 = (r6 < 0.0010000000474974513)
			r6 = fma(r23, 8.8750006752088826, 1)
			r23 = fma(r24, r25, r22)
			r24 = fma(5.7500006053596877, r17, 1.7100000381469727)
			r22 = fma(5.7500006053596877, r17, 1.7100000381469727)
			r17 = (r3 >= 0.15999999642372131)
			r27 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.15999999642372131))
			r28 = (r3 >= 0.27000001072883606)
			r29 = (r28 and 1.0 or 0.0)
			r28 = (r3 + (-0.27000001072883606))
			r30 = r5
			r5 = r1
			r1 = r21
			if r26 then
				r26 = (r7 * r8)
				r21 = (r7 * r14)
				r31 = (r7 * r11)
				r32 = fma(r19, r9, r26)
				r26 = fma(r19, r15, r21)
				r21 = fma(r19, r12, r31)
				r31 = fma(r20, r10, r32)
				r32 = fma(r20, r16, r26)
				r26 = fma(r20, r13, r21)
				r21 = (0.0 + r31)
				r31 = (0.0 + r32)
				r32 = (0.0 + r26)
				r30 = r32
				r5 = r31
				r1 = r21
			end
			r21 = (r30 * r30)
			r31 = fma(r6, r25, r18)
			r25 = (0.0 - r27)
			r18 = fma(r2, r25, r2)
			r2 = fma(1.0370368898650806, r28, 2.4900000095367432)
			r25 = fma(2.909089923890297, r17, 2.1700000762939453)
			r6 = (0.0 - r29)
			r32 = fma(r27, r6, r27)
			r27 = fma(r5, r5, r21)
			r21 = fma(2.909089923890297, r17, 2.1700000762939453)
			r17 = fma(r24, r18, r23)
			r23 = A.ScaleAttr[4]
			r24 = fma(r22, r18, r31)
			r31 = fma(1.0370368898650806, r28, 2.4900000095367432)
			r28 = (r3 >= 0.54000002145767212)
			r18 = (r28 and 1.0 or 0.0)
			r28 = fma(r1, r1, r27)
			r27 = (r3 + (-0.54000002145767212))
			r22 = rsq(r28)
			r28 = fma(r25, r32, r17)
			r17 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r18)
			r33 = fma(r29, r26, r29)
			r26 = fma(r21, r32, r24)
			r21 = A.EmtMat1Attr[4]
			r24 = fma(0.50000006478766035, r27, 2.7699999809265137)
			r32 = A.ScaleAttr[2]
			r29 = fma(0.50000006478766035, r27, 2.7699999809265137)
			r27 = fma(r2, r33, r28)
			r28 = (0.0 - r3)
			r2 = fma(r18, r28, r18)
			r18 = fma(r31, r33, r26)
			K[8] = (r22 * r5)
			K[11] = (r22 * r1)
			K[17] = (r22 * r30)
			r22 = fma(r24, r2, r27)
			r24 = fma(r29, r2, r18)
			r29 = (0.0 - W[16][3])
			r2 = (K[8] * r29)
			r29 = (0.0 - W[16][1])
			r18 = (K[11] * r29)
			r29 = fma(r3, 3, r22)
			r22 = fma(r3, 3, r24)
			r24 = (0.0 - W[16][2])
			r3 = (0.0 - r2)
			r2 = fma(K[11], r24, r3)
			r24 = fma(r7, r23, r17)
			r17 = fma(r19, r23, r25)
			r25 = (0.0 - W[16][2])
			r19 = (K[17] * r25)
			r25 = (0.0 - W[16][3])
			r7 = (0.0 - r18)
			r18 = fma(K[17], r25, r7)
			r7 = (r4 * r29)
			r4 = (r2 * r2)
			r29 = fma(r20, r23, r6)
			r6 = (r22 * r32)
			r32 = A.EmtMat0Attr[4]
			r22 = (0.0 - W[16][1])
			r20 = (0.0 - r19)
			r19 = fma(K[8], r22, r20)
			r22 = (r24 * r8)
			r8 = fma(r18, r18, r4)
			r4 = (r24 * r11)
			r11 = (r24 * r14)
			K[16] = (r6 * D[3][3])
			K[7] = (r7 * D[3][2])
			r7 = fma(r19, r19, r8)
			r8 = fma(r17, r12, r4)
			r4 = rsq(r7)
			r7 = A.EmtMat2Attr[4]
			r12 = fma(r17, r15, r11)
			r15 = fma(r17, r9, r22)
			r9 = fma(r29, r13, r8)
			r8 = fma(r29, r16, r12)
			r12 = fma(r29, r10, r15)
			K[13] = (r2 * r4)
			K[14] = (r9 + r32)
			K[15] = (r18 * r4)
			K[10] = (r19 * r4)
			K[9] = (r8 + r21)
			K[12] = (r12 + r7)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r8 = (r6 ~= 0)
			r6 = r5
			if r7 then
				r5 = 0.5
			else
				r5 = 0
			end
			r9 = r5
			if r8 then
				r6 = 0.5
			end
			r5 = r6
			if (not r7) then
				r9 = (-0.5)
			end
			if (not r8) then
				r5 = (-0.5)
			end
			r8 = fma(0.5, 0.89999997615814209, r5)
			r5 = fma(0.5, 0, r9)
			r9 = (K[16] * r8)
			r8 = (K[7] * r5)
			r5 = (K[17] * r9)
			r7 = (K[8] * r9)
			r6 = (K[11] * r9)
			r9 = fma(K[13], r8, r5)
			r5 = fma(K[15], r8, r7)
			r7 = fma(K[10], r8, r6)
			r8 = (r9 + K[14])
			r9 = (r5 + K[9])
			r5 = (0.0 + r8)
			r8 = (r7 + K[12])
			r7 = (0.0 + r9)
			r9 = (r5 * W[11][1])
			r6 = (r5 * W[10][1])
			r10 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = (0.0 + r8)
			r8 = fma(r7, W[11][2], r9)
			r9 = fma(r7, W[10][2], r6)
			r6 = fma(r7, W[9][2], r10)
			r10 = fma(r7, W[8][2], r11)
			r7 = fma(r5, W[11][3], r8)
			r8 = fma(r5, W[10][3], r9)
			r9 = fma(r5, W[9][3], r6)
			r6 = fma(r5, W[8][3], r10)
			r5 = (r7 + W[11][4])
			r7 = (r8 + W[10][4])
			r8 = (r9 + W[9][4])
			r9 = (r6 + W[8][4])
			r2 = r9
			r3 = r8
			r1 = r7
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

