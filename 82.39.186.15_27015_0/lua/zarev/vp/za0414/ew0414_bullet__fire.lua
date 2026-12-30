-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_bullet__fire.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.RandomAttr[1]
			r13 = A.ScaleAttr[1]
			r14 = (r4 * r4)
			r15 = (r2 * r2)
			r16 = (r5 * r5)
			r17 = fma(r6, r6, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r8, r8, r16)
			r16 = fma(r9, r9, r17)
			r17 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r18 = fma(r11, r11, r15)
			K[11] = sqrt(r17)
			r15 = mn(0.0, r12)
			K[10] = sqrt(r18)
			r12 = (r15 + (-0.0))
			r15 = clamp(r12, 0.0, 1.0)
			r12 = (r14 > 0.0)
			r14 = (K[11] > 0.0)
			r19 = (r15 + r13)
			r15 = r17
			r13 = r18
			if r12 then
				r20 = rsq(r16)
				r16 = r20
			else
				r16 = 0
			end
			r20 = r16
			if (not r12) then
				r20 = 0
			end
			r16 = r20
			if r14 then
				r21 = rsq(r17)
				r15 = r21
			end
			r21 = (K[10] > 0.0)
			if r21 then
				r17 = rsq(r18)
				r13 = r17
			end
			r17 = r13
			if r12 then
				r13 = (r20 * r4)
				r18 = r13
			else
				r18 = 0
			end
			if r12 then
				r13 = (r20 * r6)
				r22 = r13
			else
				r22 = 0
			end
			if r12 then
				r12 = (r20 * r9)
				r16 = r12
			end
			if r14 then
				r12 = (r15 * r2)
				r20 = r12
			else
				r20 = 0
			end
			if r14 then
				r12 = (r15 * r7)
				r13 = r12
			else
				r13 = 0
			end
			if r14 then
				r14 = (r15 * r10)
				r15 = r14
			else
				r15 = 0
			end
			if (not r21) then
				r17 = 0
			end
			r14 = r17
			if r21 then
				r12 = (r17 * r5)
				r23 = r12
			else
				r23 = 0
			end
			r12 = r23
			if r21 then
				r23 = (r17 * r8)
				r24 = r23
			else
				r24 = 0
			end
			if r21 then
				r23 = (r17 * r11)
				r14 = r23
			end
			if (not r21) then
				r12 = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.ScaleAttr[2]
			r23 = (r3 >= 0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.31000000238418579)
			r25 = (r23 and 1.0 or 0.0)
			r23 = (r3 + 0)
			r26 = (r3 + (-0.31000000238418579))
			r27 = fma(r17, (-1), 1)
			r28 = fma(r23, (-0.29032249381217268), 1)
			r29 = fma(r17, (-1), 1)
			r30 = (0.0 - r25)
			r31 = fma(r17, r30, r17)
			r30 = fma(r23, (-0.29032249381217268), 1)
			r23 = fma((-0.51851872292403633), r26, 0.9100000262260437)
			r17 = (r3 >= 0.57999998331069946)
			r32 = (r17 and 1.0 or 0.0)
			r17 = fma((-0.51851872292403633), r26, 0.9100000262260437)
			r26 = A.ScaleAttr[4]
			r33 = fma(r28, r31, r27)
			r28 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r34 = A.LocalVecAttr[3]
			r35 = fma(r30, r31, r29)
			r29 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r36 = (r1 + D[2][4])
			r1 = (0.0 - r32)
			r37 = fma(r25, r1, r25)
			r25 = (r3 + (-0.57999998331069946))
			r1 = (r3 >= 0.80000001192092896)
			r38 = (r1 and 1.0 or 0.0)
			r1 = (r3 + (-0.80000001192092896))
			r39 = (r3 >= 1)
			r3 = (r39 and 1.0 or 0.0)
			r39 = fma(r23, r37, r33)
			r33 = fma((-1.3636361050212029), r25, 0.76999998092651367)
			r23 = (0.0 - r38)
			r40 = fma(r32, r23, r32)
			r32 = fma((-1.3636361050212029), r25, 0.76999998092651367)
			r25 = fma(r17, r37, r35)
			r35 = fma(r1, (-2.3500001341104588), 0.4699999988079071)
			r37 = fma(r1, (-2.3500001341104588), 0.4699999988079071)
			r1 = fma(r33, r40, r39)
			r39 = (0.0 - r3)
			r33 = fma(r38, r39, r38)
			r38 = fma(r32, r40, r25)
			r25 = (r36 * (-0.058893721300315914))
			r32 = exp2(r25)
			r25 = fma((-24.496584494012286), r32, 24.496584494012286)
			r32 = (0.0 - r25)
			r25 = (r36 + r32)
			r32 = (r25 * 24.99998658896212)
			r25 = (r32 * 0.00050000002374872565)
			r32 = (r25 * 0)
			r40 = (r25 * (-1))
			r39 = (r25 * 0)
			r25 = (r40 * r22)
			r22 = fma(r37, r33, r1)
			r37 = (r40 * r13)
			r13 = (r40 * r24)
			r24 = fma(r35, r33, r38)
			r38 = fma(r32, r18, r25)
			r25 = fma(r3, 0, r22)
			r22 = fma(r32, r20, r37)
			r37 = fma(r32, r12, r13)
			r32 = fma(r3, 0, r24)
			r24 = fma(r39, r16, r38)
			r38 = (r19 * r25)
			r25 = (r36 * (-0.058893721300315914))
			r36 = exp2(r25)
			r25 = fma(r36, (-24.99998658896212), 24.99998658896212)
			r36 = fma(r39, r15, r22)
			r22 = A.EmtMat0Attr[4]
			r15 = fma(r25, r28, r24)
			r24 = A.EmtMat1Attr[4]
			r28 = (r32 * r21)
			K[12] = (r38 * D[3][2])
			r38 = fma(r39, r14, r37)
			r37 = fma(r25, r27, r36)
			r27 = fma(r15, r26, r29)
			K[7] = (r28 * D[3][3])
			r28 = fma(r25, r34, r38)
			r25 = fma(r37, r26, r31)
			r37 = A.EmtMat2Attr[4]
			r31 = (r27 * r4)
			r4 = (r27 * r6)
			r6 = fma(r28, r26, r30)
			r28 = fma(r25, r2, r31)
			r31 = (r27 * r9)
			r27 = fma(r25, r7, r4)
			r4 = fma(r6, r5, r28)
			r28 = fma(r25, r10, r31)
			r31 = fma(r6, r8, r27)
			K[13] = (r4 + r22)
			r4 = fma(r6, r11, r28)
			K[9] = (r31 + r24)
			K[8] = (r4 + r37)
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
			r6 = K[10]
			r7 = K[11]
			r8 = band(f2i(r5), 1)
			r9 = (r8 ~= 0)
			r8 = band(f2i(r5), 2)
			r5 = (r8 ~= 0)
			if r9 then
				r6 = 0.5
			end
			r8 = r6
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r9) then
				r8 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r6)
			r6 = (K[12] * r5)
			r5 = (K[7] * r8)
			r8 = (r6 * W[12][1])
			r9 = (r6 * W[13][1])
			r7 = fma(r5, W[12][2], r8)
			r8 = (r6 * W[14][1])
			r6 = fma(r5, W[13][2], r9)
			r9 = fma(0.0, W[12][3], r7)
			r7 = fma(r5, W[14][2], r8)
			r5 = fma(0.0, W[13][3], r6)
			r6 = (r9 + W[12][4])
			r9 = fma(0.0, W[14][3], r7)
			r7 = (r5 + W[13][4])
			r5 = (r6 + K[13])
			r6 = (r9 + W[14][4])
			r9 = (r7 + K[9])
			r7 = (r5 * W[11][1])
			r8 = (r5 * W[10][1])
			r10 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = (r6 + K[8])
			r6 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r8)
			r8 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r11)
			r9 = fma(r5, W[11][3], r6)
			r6 = fma(r5, W[10][3], r7)
			r7 = fma(r5, W[9][3], r8)
			r8 = fma(r5, W[8][3], r10)
			r5 = (r9 + W[11][4])
			r9 = (r6 + W[10][4])
			r6 = (r7 + W[9][4])
			r7 = (r8 + W[8][4])
			r2 = r7
			r4 = r6
			r1 = r9
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

